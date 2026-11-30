import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../database/daos/dao_support.dart';
import '../../errors/error_handler.dart';

/// Persistence contract backing [LedgerNameService].
abstract interface class LedgerNameStore {
  Future<String?> readNameForAccount(String accountId);

  Future<void> upsertName({required String accountId, required String name});

  Future<void> deleteForeignAccount(String accountId);

  Future<void> clear();
}

/// Session lifecycle states relevant to displaying and persisting the ledger
/// name.
enum LedgerNameSessionStatus {
  /// Authentication has not finished initializing; hide without deleting cache.
  unresolved,

  /// An initialized, authenticated session is active for an account.
  authenticated,

  /// An initialized pending flow (such as password recovery) where the ledger
  /// name must stay hidden without discarding the account's cached row.
  hidden,

  /// No active authenticated session (confirmed logout, session loss, guest,
  /// pending email verification, or pending ledger-link confirmation); hide and
  /// delete any cached row.
  cleared,
}

typedef _LedgerNameSyncKey = (
  LedgerNameSessionStatus status,
  String? accountId,
  String? suppliedName,
);

/// Manages the account-scoped display ledger name synchronized with the
/// app-level auth lifecycle.
///
/// All persistence reads, upserts, and cleanup operations are serialized across
/// account transitions and guarded by a monotonic generation counter so delayed
/// database work for a prior account cannot restore its name after logout or
/// overwrite/delete a newer account's name.
class LedgerNameService {
  LedgerNameService(LedgerNameStore store, {ErrorHandler? errorHandler})
    : this._(store, errorHandler);

  LedgerNameService._(this._store, this._errorHandler);

  final LedgerNameStore _store;
  final ErrorHandler? _errorHandler;

  final ValueNotifier<String?> _ledgerName = ValueNotifier<String?>(null);
  Future<void>? _queue;
  int _generation = 0;
  String? _activeAccountId;
  _LedgerNameSyncKey? _lastSynced;
  bool _disposed = false;

  /// Reactive listenable emitting the currently visible ledger name, or `null`
  /// when hidden or unavailable.
  ValueListenable<String?> get ledgerNameListenable => _ledgerName;

  /// Synchronous snapshot of the currently visible ledger name.
  String? get currentLedgerName => _ledgerName.value;

  /// The account ID currently authorized to display/read a cached ledger name.
  String? get activeAccountId => _activeAccountId;

  /// Completes once all currently queued persistence work has finished.
  Future<void> get pendingWork => _queue ?? Future<void>.value();

  /// Synchronizes the service with the latest app-level auth lifecycle state.
  Future<void> syncSession({
    required LedgerNameSessionStatus status,
    String? accountId,
    String? suppliedName,
  }) {
    if (_disposed) return Future<void>.value();

    final normalizedAccountId = status == LedgerNameSessionStatus.authenticated
        ? trimmedOrNull(accountId)
        : null;
    final effectiveStatus =
        status == LedgerNameSessionStatus.authenticated &&
            normalizedAccountId == null
        ? LedgerNameSessionStatus.cleared
        : status;
    final normalizedSuppliedName =
        effectiveStatus == LedgerNameSessionStatus.authenticated
        ? trimmedOrNull(suppliedName)
        : null;

    final nextKey = (
      effectiveStatus,
      normalizedAccountId,
      normalizedSuppliedName,
    );
    if (_lastSynced == nextKey) {
      return pendingWork;
    }
    _lastSynced = nextKey;

    final generation = ++_generation;

    switch (effectiveStatus) {
      case LedgerNameSessionStatus.unresolved:
      case LedgerNameSessionStatus.hidden:
        _activeAccountId = null;
        _setVisibleName(null);
        return pendingWork;

      case LedgerNameSessionStatus.cleared:
        _activeAccountId = null;
        _setVisibleName(null);
        return _enqueue(
          () async {
            if (_disposed || generation != _generation) return;
            await _store.clear();
          },
          onError: () {
            if (generation == _generation) {
              _lastSynced = null;
            }
          },
        );

      case LedgerNameSessionStatus.authenticated:
        final targetAccountId = normalizedAccountId!;
        final accountChanged = _activeAccountId != targetAccountId;
        _activeAccountId = targetAccountId;

        if (normalizedSuppliedName != null) {
          _setVisibleName(normalizedSuppliedName);
          return _enqueue(
            () async {
              if (_disposed || generation != _generation) return;
              await _store.upsertName(
                accountId: targetAccountId,
                name: normalizedSuppliedName,
              );
              if (_disposed || generation != _generation) return;
              _setVisibleName(normalizedSuppliedName);
            },
            onError: () {
              if (generation == _generation) {
                _lastSynced = null;
              }
            },
          );
        }

        if (accountChanged) {
          _setVisibleName(null);
        }
        return _enqueue(
          () async {
            if (_disposed || generation != _generation) return;
            await _store.deleteForeignAccount(targetAccountId);
            if (_disposed || generation != _generation) return;
            final cached = await _store.readNameForAccount(targetAccountId);
            if (_disposed || generation != _generation) return;
            _setVisibleName(trimmedOrNull(cached));
          },
          onError: () {
            if (generation == _generation) {
              _lastSynced = null;
            }
          },
        );
    }
  }

  /// Reads the cached ledger name for [accountId], returning `null` unless
  /// [accountId] matches the currently active authenticated account.
  Future<String?> readLedgerNameForAccount(String accountId) async {
    final normalized = trimmedOrNull(accountId);
    if (_disposed || normalized == null || normalized != _activeAccountId) {
      return null;
    }
    final generation = _generation;
    String? result;
    await _enqueue(() async {
      if (_disposed ||
          generation != _generation ||
          _activeAccountId != normalized) {
        result = null;
        return;
      }
      final cached = await _store.readNameForAccount(normalized);
      if (_disposed ||
          generation != _generation ||
          _activeAccountId != normalized) {
        result = null;
        return;
      }
      result = trimmedOrNull(cached);
    });
    return result;
  }

  /// Reads the cached ledger name for the currently active authenticated
  /// account, or returns `null` when no authenticated account is active.
  Future<String?> readActiveLedgerName() {
    final active = _activeAccountId;
    if (_disposed || active == null) return Future<String?>.value(null);
    return readLedgerNameForAccount(active);
  }

  Future<void> _enqueue(Future<void> Function() task, {VoidCallback? onError}) {
    final previous = _queue;
    late final Future<void> next;
    Future<void> run() async {
      try {
        if (previous != null) {
          await previous;
        }
        await task();
      } catch (error) {
        onError?.call();
        await _errorHandler?.handle(error);
      } finally {
        if (identical(_queue, next)) {
          _queue = null;
        }
      }
    }

    next = run();
    _queue = next;
    return next;
  }

  void _setVisibleName(String? value) {
    if (_disposed) return;
    if (_ledgerName.value != value) {
      _ledgerName.value = value;
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _generation++;
    _activeAccountId = null;
    _ledgerName.dispose();
  }
}
