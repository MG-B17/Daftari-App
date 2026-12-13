import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../../core/errors/app_exception.dart';
import '../../../session/data/services/supabase_bootstrap.dart';

sealed class CloudAccountDeletionOutcome {
  const CloudAccountDeletionOutcome();
}

final class CloudAccountDeleted extends CloudAccountDeletionOutcome {
  const CloudAccountDeleted({this.alreadyDeleted = false});

  final bool alreadyDeleted;
}

final class CloudAccountDeletionInvalidPassword
    extends CloudAccountDeletionOutcome {
  const CloudAccountDeletionInvalidPassword();
}

final class CloudAccountDeletionUnauthorized
    extends CloudAccountDeletionOutcome {
  const CloudAccountDeletionUnauthorized();
}

enum CloudAccountDeletionStatus { deleted, notDeleted }

typedef AccountDeletionFunctionCaller = Future<sb.FunctionResponse> Function(
  String functionName, {
  required Map<String, dynamic> body,
  Map<String, String>? headers,
});

abstract interface class AccountDeletionCloudService {
  bool get isConfigured;

  Future<CloudAccountDeletionOutcome> requestDeletion({
    required String password,
    required String requestId,
    required String confirmationToken,
  });

  Future<CloudAccountDeletionStatus> checkDeletionStatus({
    required String requestId,
    required String confirmationToken,
  });
}

/// Invokes the `delete-account` Supabase Edge Function using the authenticated
/// caller's session token so privileged admin deletion credentials remain
/// strictly on the server.
class SupabaseAccountDeletionService implements AccountDeletionCloudService {
  SupabaseAccountDeletionService(
    SupabaseBootstrap bootstrap, {
    AccountDeletionFunctionCaller? functionCaller,
  }) : this._(bootstrap, functionCaller);

  SupabaseAccountDeletionService._(this._bootstrap, this._functionCaller);

  static const deleteAccountFunctionName = 'delete-account';

  final SupabaseBootstrap _bootstrap;
  final AccountDeletionFunctionCaller? _functionCaller;

  @override
  bool get isConfigured => _functionCaller != null || _bootstrap.isConfigured;

  @override
  Future<CloudAccountDeletionOutcome> requestDeletion({
    required String password,
    required String requestId,
    required String confirmationToken,
  }) async {
    try {
      final response = await _invoke(
        body: {
          'action': 'delete',
          'password': password,
          'request_id': requestId,
          'confirmation_token': confirmationToken,
        },
        includeAuthHeader: true,
      );
      return _parseDeleteResponse(response.status, response.data);
    } on sb.FunctionException catch (error) {
      return _mapFunctionException(error);
    } on sb.AuthRetryableFetchException {
      throw const NetworkException();
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException();
    } on HttpException {
      throw const NetworkException();
    }
  }

  @override
  Future<CloudAccountDeletionStatus> checkDeletionStatus({
    required String requestId,
    required String confirmationToken,
  }) async {
    try {
      final response = await _invoke(
        body: {
          'action': 'status',
          'request_id': requestId,
          'confirmation_token': confirmationToken,
        },
        includeAuthHeader: false,
      );
      if (response.status != 200) {
        throw const UnexpectedException();
      }
      final map = _decodeBodyMap(response.data);
      final status = map?['status'];
      if (status == 'deleted') return CloudAccountDeletionStatus.deleted;
      if (status == 'not_deleted') return CloudAccountDeletionStatus.notDeleted;
      throw const UnexpectedException();
    } on sb.FunctionException catch (error) {
      if (error.status == 403) {
        throw const AuthException();
      }
      throw const NetworkException();
    } on sb.AuthRetryableFetchException {
      throw const NetworkException();
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException();
    } on HttpException {
      throw const NetworkException();
    }
  }

  Future<sb.FunctionResponse> _invoke({
    required Map<String, dynamic> body,
    required bool includeAuthHeader,
  }) async {
    final caller = _functionCaller;
    if (caller != null) {
      return caller(deleteAccountFunctionName, body: body);
    }
    final client = _bootstrap.client;
    if (client == null) {
      throw const AuthException();
    }
    final headers = <String, String>{};
    if (includeAuthHeader) {
      final accessToken = client.auth.currentSession?.accessToken;
      if (accessToken != null && accessToken.trim().isNotEmpty) {
        headers['Authorization'] = 'Bearer ${accessToken.trim()}';
      }
    }
    return client.functions.invoke(
      deleteAccountFunctionName,
      body: body,
      headers: headers.isEmpty ? null : headers,
    );
  }

  static CloudAccountDeletionOutcome _parseDeleteResponse(
    int statusCode,
    Object? rawBody,
  ) {
    final map = _decodeBodyMap(rawBody);
    if (statusCode == 200 && map?['status'] == 'deleted') {
      return CloudAccountDeleted(
        alreadyDeleted: map?['already_deleted'] == true,
      );
    }
    final errorCode = map?['error'];
    if (statusCode == 403 && errorCode == 'invalid_password') {
      return const CloudAccountDeletionInvalidPassword();
    }
    if (statusCode == 403 && errorCode == 'forbidden') {
      throw const AuthException();
    }
    if (statusCode == 401) {
      return const CloudAccountDeletionUnauthorized();
    }
    if (statusCode >= 500 || statusCode == 0) {
      throw const NetworkException();
    }
    throw const UnexpectedException();
  }

  static CloudAccountDeletionOutcome _mapFunctionException(
    sb.FunctionException error,
  ) {
    final map = _decodeBodyMap(error.details);
    final errorCode = map?['error'];
    if (error.status == 403 && errorCode == 'invalid_password') {
      return const CloudAccountDeletionInvalidPassword();
    }
    if (error.status == 403 && errorCode == 'forbidden') {
      throw const AuthException();
    }
    if (error.status == 401) {
      return const CloudAccountDeletionUnauthorized();
    }
    if (error.status >= 500 || error.status == 0) {
      throw const NetworkException();
    }
    throw const UnexpectedException();
  }

  static Map<String, dynamic>? _decodeBodyMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}
