import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../../core/errors/app_exception.dart';
import '../../domain/entities/account_deletion_entities.dart';

/// Persists an in-flight or interrupted account deletion request in
/// [FlutterSecureStorage], isolated from the App Lock PIN record, so both the
/// foreground app and Android's headless backup worker observe the pending
/// deletion and can recover the recorded keep-or-erase choice across restarts.
class PendingAccountDeletionStorage {
  const PendingAccountDeletionStorage(this._secureStorage);

  static const pendingDeletionKey = 'daftari.auth.pending_deletion.v1';

  final FlutterSecureStorage _secureStorage;

  Future<bool> hasPendingDeletion() async {
    try {
      final raw = await _secureStorage.read(key: pendingDeletionKey);
      return raw != null && raw.trim().isNotEmpty;
    } catch (_) {
      throw const StorageException();
    }
  }

  Future<PendingAccountDeletion?> readPendingDeletion() async {
    try {
      final raw = await _secureStorage.read(key: pendingDeletionKey);
      if (raw == null || raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return _decode(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> writePendingDeletion(PendingAccountDeletion pending) async {
    try {
      final encoded = jsonEncode(_encode(pending));
      await _secureStorage.write(key: pendingDeletionKey, value: encoded);
    } catch (_) {
      throw const StorageException();
    }
  }

  Future<void> clearPendingDeletion({String? requestId}) async {
    try {
      if (requestId != null) {
        final current = await readPendingDeletion();
        if (current != null && current.requestId != requestId) {
          return;
        }
      }
      await _secureStorage.delete(key: pendingDeletionKey);
    } catch (_) {
      throw const StorageException();
    }
  }

  static Map<String, dynamic> _encode(PendingAccountDeletion pending) => {
    'request_id': pending.requestId,
    'confirmation_token': pending.confirmationToken,
    'user_id': pending.userId,
    'email': pending.email,
    'local_choice': pending.localChoice.name,
    'stage': pending.stage.name,
    'recorded_at': pending.recordedAt.toUtc().toIso8601String(),
    'local_ledger_finalized': pending.localLedgerFinalized,
    if (pending.knownDeviceId != null) 'known_device_id': pending.knownDeviceId,
  };

  static PendingAccountDeletion _decode(Map<String, dynamic> json) =>
      PendingAccountDeletion(
        requestId: json['request_id'] as String,
        confirmationToken: json['confirmation_token'] as String,
        userId: json['user_id'] as String,
        email: json['email'] as String,
        localChoice: _parseChoice(json['local_choice'] as String),
        stage: _parseStage(json['stage'] as String),
        recordedAt: DateTime.parse(json['recorded_at'] as String).toUtc(),
        localLedgerFinalized:
            (json['local_ledger_finalized'] as bool?) ?? false,
        knownDeviceId: json['known_device_id'] as String?,
      );

  static AccountDeletionLocalChoice _parseChoice(String value) =>
      switch (value) {
        'keepOfflineCopy' => AccountDeletionLocalChoice.keepOfflineCopy,
        'eraseLocalLedger' => AccountDeletionLocalChoice.eraseLocalLedger,
        'none' => AccountDeletionLocalChoice.none,
        _ => throw FormatException('Unknown deletion choice: $value'),
      };

  static PendingAccountDeletionStage _parseStage(String value) =>
      switch (value) {
        'requestDispatched' => PendingAccountDeletionStage.requestDispatched,
        'serverDeleted' => PendingAccountDeletionStage.serverDeleted,
        _ => throw FormatException('Unknown deletion stage: $value'),
      };
}
