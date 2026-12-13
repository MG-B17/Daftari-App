import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:daftariapp/core/database/app_database.dart';
import 'package:daftariapp/core/errors/app_exception.dart';
import 'package:daftariapp/core/errors/error_handler.dart';
import 'package:daftariapp/core/services/connectivity/connectivity_service.dart';
import 'package:daftariapp/core/services/ledger_name/ledger_name_service.dart';
import 'package:daftariapp/core/services/logger/app_logger.dart';
import 'package:daftariapp/core/services/session_commit_gate/session_commit_gate.dart';
import 'package:daftariapp/features/auth/delete_account/data/repositories/account_deletion_repository_impl.dart';
import 'package:daftariapp/features/auth/delete_account/data/services/pending_account_deletion_storage.dart';
import 'package:daftariapp/features/auth/delete_account/data/services/supabase_account_deletion_service.dart';
import 'package:daftariapp/features/auth/delete_account/domain/entities/account_deletion_entities.dart';
import 'package:daftariapp/features/auth/session/data/repositories/auth_session_repository_impl.dart';
import 'package:daftariapp/features/auth/session/data/services/auth_error_mapper.dart';
import 'package:daftariapp/features/auth/session/data/services/ledger_owner_storage.dart';
import 'package:daftariapp/features/auth/session/data/services/supabase_auth_service.dart';
import 'package:daftariapp/features/auth/session/domain/entities/auth_outcome.dart';
import 'package:daftariapp/features/auth/session/domain/entities/auth_session_event.dart';
import 'package:daftariapp/features/auth/session/domain/entities/auth_user.dart';
import 'package:daftariapp/features/auth/session/domain/usecases/ledger_link_evaluator.dart';
import 'package:daftariapp/features/backup/data/repositories/drift_backup_local_store.dart';
import 'package:daftariapp/features/backup/data/services/backup_device_storage.dart';
import 'package:daftariapp/features/backup/domain/entities/backup_batch.dart';
import 'package:daftariapp/features/backup/domain/entities/backup_eligibility.dart';
import 'package:daftariapp/features/backup/domain/entities/backup_schedule.dart';
import 'package:daftariapp/features/backup/domain/repositories/backup_scheduler.dart';
import 'package:daftariapp/features/restore/data/services/restore_transfer_storage.dart';
import 'package:daftariapp/features/restore/domain/entities/restore_entities.dart';
import 'package:daftariapp/features/security/data/services/secure_storage_service.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../backup/domain/backup_domain_fakes.dart';

const _userA = AuthUser(
  id: '11111111-1111-4111-8111-111111111111',
  email: 'owner-a@shop.com',
  shopName: 'Shop A',
  emailVerified: true,
);

const _userB = AuthUser(
  id: '22222222-2222-4222-8222-222222222222',
  email: 'owner-b@shop.com',
  shopName: 'Shop B',
  emailVerified: true,
);

class _FakeAuthService implements AuthService {
  _FakeAuthService({this.user, this.commitGate});

  final StreamController<AuthSessionEvent> _controller =
      StreamController<AuthSessionEvent>.broadcast();
  final SessionCommitGate? commitGate;

  AuthUser? user;
  String validPassword = 'correct-password';
  int signOutCalls = 0;
  final List<String?> signOutExpectedUserIds = [];

  @override
  bool get isConfigured => true;

  @override
  AuthUser? get currentUser => user;

  @override
  Future<AuthUser?> getCurrentUser() async => user;

  @override
  Stream<AuthSessionEvent> watchAuthChanges() => _controller.stream;

  @override
  Future<AuthUser> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (password != validPassword) {
      throw const AuthException();
    }
    final active = user;
    if (active != null && active.email == email) {
      return active;
    }
    if (email == _userA.email) {
      user = _userA;
      return _userA;
    }
    if (email == _userB.email) {
      user = _userB;
      return _userB;
    }
    throw const AuthException();
  }

  @override
  Future<AuthUser> signUpWithPassword({
    required String email,
    required String password,
    required String shopName,
  }) => throw UnimplementedError();

  @override
  Future<void> signOut({String? expectedUserId}) {
    Future<void> performSignOut() async {
      signOutExpectedUserIds.add(expectedUserId);
      if (expectedUserId != null && user?.id != expectedUserId) return;
      signOutCalls++;
      user = null;
      _controller.add(const AuthSessionSignedOut());
    }

    final gate = commitGate;
    return gate == null
        ? performSignOut()
        : gate.runSessionInvalidation(performSignOut);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      throw UnimplementedError();

  @override
  Future<void> resendVerificationEmail(String email) =>
      throw UnimplementedError();

  @override
  Future<void> updatePassword(String newPassword) => throw UnimplementedError();

  Future<void> dispose() => _controller.close();
}

class _FakeCloudDeletionService implements AccountDeletionCloudService {
  @override
  bool isConfigured = true;

  bool failNextRequestWithNetwork = false;
  bool deleteOnServerBeforeNetworkDrop = false;
  bool failNextStatusWithNetwork = false;
  CloudAccountDeletionOutcome? forcedOutcome;

  final Map<String, String> serverDeletedRequests = {};
  int requestCalls = 0;
  int statusCalls = 0;

  @override
  Future<CloudAccountDeletionOutcome> requestDeletion({
    required String password,
    required String requestId,
    required String confirmationToken,
  }) async {
    requestCalls++;
    final storedToken = serverDeletedRequests[requestId];
    if (storedToken != null) {
      if (storedToken != confirmationToken) {
        throw const AuthException();
      }
      return const CloudAccountDeleted(alreadyDeleted: true);
    }
    if (failNextRequestWithNetwork) {
      failNextRequestWithNetwork = false;
      if (deleteOnServerBeforeNetworkDrop) {
        deleteOnServerBeforeNetworkDrop = false;
        serverDeletedRequests[requestId] = confirmationToken;
      }
      throw const NetworkException();
    }
    if (forcedOutcome case final forced?) {
      forcedOutcome = null;
      return forced;
    }
    serverDeletedRequests[requestId] = confirmationToken;
    return const CloudAccountDeleted();
  }

  @override
  Future<CloudAccountDeletionStatus> checkDeletionStatus({
    required String requestId,
    required String confirmationToken,
  }) async {
    statusCalls++;
    if (failNextStatusWithNetwork) {
      failNextStatusWithNetwork = false;
      throw const NetworkException();
    }
    final storedToken = serverDeletedRequests[requestId];
    if (storedToken != null) {
      if (storedToken != confirmationToken) {
        throw const AuthException();
      }
      return CloudAccountDeletionStatus.deleted;
    }
    return CloudAccountDeletionStatus.notDeleted;
  }
}

class _FakeBackupScheduler implements BackupScheduler {
  int cancelCalls = 0;

  @override
  Future<void> cancelScheduledBackup() async {
    cancelCalls++;
  }

  @override
  Future<void> syncSchedule(
    BackupScheduleState scheduleState, {
    required DateTime now,
  }) async {}
}

class _MockConnectivity extends Mock implements Connectivity {}

PendingRestoreTransfer _makePendingTransfer(String ownerUserId) {
  final confirmedAt = DateTime.utc(2026, 12, 1, 10);
  final preview = CloudBackupSnapshotPreview(
    version: 'v-1',
    ownerUserId: ownerUserId,
    activeDeviceId: 'device-1',
    confirmedAt: confirmedAt,
    customerCount: 1,
    deletedCustomerCount: 0,
    transactionCount: 1,
    deletedTransactionCount: 0,
    auditLogCount: 0,
  );
  return PendingRestoreTransfer(
    requestId: 'req-transfer-1',
    ownerUserId: ownerUserId,
    targetDeviceId: 'device-1',
    expectedVersion: 'v-1',
    expectedActiveDeviceId: 'device-1',
    confirmedAt: confirmedAt,
    requiresTakeover: false,
    requiresReplacement: true,
    consentedLocalRevisionStamp: 'stamp-1',
    stage: RestoreTransferStage.takeoverPending,
    cloudPreview: preview,
  );
}

CloudBackupSnapshot _makeSnapshot(String ownerUserId) {
  final transfer = _makePendingTransfer(ownerUserId);
  return CloudBackupSnapshot(
    preview: transfer.cloudPreview,
    customers: const [],
    transactions: const [],
    auditLogs: const [],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late File dbFile;
  late AppDatabase db;
  late FlutterSecureStorage secureStorage;
  late SessionCommitGate commitGate;
  late _FakeAuthService authService;
  late _FakeCloudDeletionService cloudService;
  late PendingAccountDeletionStorage pendingStorage;
  late LedgerOwnerStorage ownerStorage;
  late BackupDeviceStorage deviceStorage;
  late RestoreTransferStorage restoreTransferStorage;
  late InMemoryBackupRunLock runLock;
  late _FakeBackupScheduler scheduler;
  late _MockConnectivity connectivity;
  late ConnectivityService connectivityService;
  late FakeDateService clock;
  late ErrorHandler errorHandler;
  late LedgerNameService ledgerNameService;

  const pinRecordPayload = '{"pinHash":"kept-pin-hash","enabled":true}';

  Future<void> seedLedger({
    required String? linkedOwnerId,
    String deviceId = 'device-1',
    String deviceSecret =
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
    bool seedPin = true,
    bool seedRestoreTransfer = true,
  }) async {
    final initialSecure = <String, String>{
      LedgerOwnerStorage.ownerKey: ?linkedOwnerId,
      BackupDeviceStorage.secretKeyFor(deviceId): deviceSecret,
      if (seedPin) SecureStorageService.recordKey: pinRecordPayload,
    };
    FlutterSecureStorage.setMockInitialValues(initialSecure);

    final now = DateTime.utc(2026, 12, 7, 10);
    await db
        .into(db.customers)
        .insert(
          CustomersCompanion.insert(
            id: 'cust-1',
            name: 'Ahmed Hassan',
            phone: const Value('01001112222'),
            createdAt: Value(now),
            updatedAt: Value(now),
            localRevision: const Value(2),
            acknowledgedRevision: const Value(2),
            syncedAt: Value(now),
          ),
        );
    // Synced credit: 500 EGP (50000 piasters)
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: 'tx-credit-1',
            customerId: 'cust-1',
            type: TransactionTypes.credit,
            amountPiasters: 50000,
            note: const Value('Groceries'),
            transactionDate: now,
            createdAt: Value(now),
            updatedAt: Value(now),
            localRevision: const Value(2),
            acknowledgedRevision: const Value(2),
            syncedAt: Value(now),
          ),
        );
    // Unsynced payment: 150 EGP (15000 piasters), localRevision=1 > acknowledgedRevision=0
    await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: 'tx-payment-unsynced',
            customerId: 'cust-1',
            type: TransactionTypes.payment,
            amountPiasters: 15000,
            note: const Value('Cash payment offline'),
            transactionDate: now,
            createdAt: Value(now),
            updatedAt: Value(now),
            localRevision: const Value(1),
            acknowledgedRevision: const Value(0),
          ),
        );
    // Audit history entry for tx-credit-1
    await db
        .into(db.transactionAuditLogs)
        .insert(
          TransactionAuditLogsCompanion.insert(
            id: 'audit-1',
            transactionId: 'tx-credit-1',
            action: TransactionAuditActions.edit,
            previousType: TransactionTypes.credit,
            previousAmountPiasters: 40000,
            previousNote: const Value('Before edit'),
            previousTransactionDate: now,
            createdAt: Value(now),
            localRevision: const Value(1),
            acknowledgedRevision: const Value(1),
            syncedAt: Value(now),
          ),
        );

    await db.backupDao.claimOrReadDeviceId(deviceId);
    await db.backupDao.updateScheduleMetadata(
      (latest, _) => latest.copyWith(
        schedule: () => 'daily',
        lastConfirmedAtIso: () => now.toIso8601String(),
        nextDueAtIso: () => now.add(const Duration(days: 1)).toIso8601String(),
      ),
    );
    if (linkedOwnerId != null) {
      await db.backupDao.claimOrReadDurableOwnerId(linkedOwnerId);
      await db.ledgerNameDao.upsertName(
        accountId: linkedOwnerId,
        name: linkedOwnerId == _userA.id ? 'Shop A' : 'Shop B',
      );
      await db
          .into(db.backupInFlightBatches)
          .insert(
            BackupInFlightBatchesCompanion.insert(
              id: const Value(1),
              batchId: 'batch-1',
              ownerUserId: linkedOwnerId,
              deviceId: deviceId,
              capturedAtIso: now.toIso8601String(),
              payloadJson: '{}',
            ),
          );
      if (seedRestoreTransfer) {
        await restoreTransferStorage.writePendingTransfer(
          transfer: _makePendingTransfer(linkedOwnerId),
          stagedSnapshot: _makeSnapshot(linkedOwnerId),
        );
      }
    }
  }

  AccountDeletionRepositoryImpl buildRepository({
    AppDatabase? database,
    Future<void> Function(PendingAccountDeletion)? beforeCloudRequestHook,
    Future<void> Function(PendingAccountDeletion)? afterServerConfirmedHook,
    Future<void> Function(PendingAccountDeletion)? afterSqlCleanupHook,
  }) {
    final targetDb = database ?? db;
    final targetOwnerStorage = LedgerOwnerStorage(
      secureStorage,
      readDurableOwnerId: targetDb.backupDao.readDurableOwnerId,
      claimDurableOwnerId: targetDb.backupDao.claimOrReadDurableOwnerId,
      clearDurableOwnerId: targetDb.backupDao.clearDurableOwnerIdIfMatches,
    );
    final targetDeviceStorage = BackupDeviceStorage(
      secureStorage,
      targetDb.backupDao,
    );
    return AccountDeletionRepositoryImpl(
      cloudService: cloudService,
      pendingStorage: pendingStorage,
      authService: authService,
      ownerStorage: targetOwnerStorage,
      deviceStorage: targetDeviceStorage,
      backupDao: targetDb.backupDao,
      restoreTransferStorage: restoreTransferStorage,
      runLock: runLock,
      scheduler: scheduler,
      connectivityService: connectivityService,
      dateService: clock,
      errorHandler: errorHandler,
      isAppLockEnabled: () async => true,
      ledgerNameService: ledgerNameService,
      beforeCloudRequestHook: beforeCloudRequestHook,
      afterServerConfirmedBeforeLocalCleanupHook: afterServerConfirmedHook,
      afterSqlCleanupBeforeSecureStorageHook: afterSqlCleanupHook,
    );
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp(
      'daftari_account_deletion_test_',
    );
    dbFile = File('${tempDir.path}${Platform.pathSeparator}daftari.sqlite');
    db = AppDatabase(NativeDatabase(dbFile));
    secureStorage = const FlutterSecureStorage();
    commitGate = SessionCommitGate();
    authService = _FakeAuthService(user: _userA, commitGate: commitGate);
    cloudService = _FakeCloudDeletionService();
    pendingStorage = PendingAccountDeletionStorage(secureStorage);
    ownerStorage = LedgerOwnerStorage(
      secureStorage,
      readDurableOwnerId: db.backupDao.readDurableOwnerId,
      claimDurableOwnerId: db.backupDao.claimOrReadDurableOwnerId,
      clearDurableOwnerId: db.backupDao.clearDurableOwnerIdIfMatches,
    );
    deviceStorage = BackupDeviceStorage(secureStorage, db.backupDao);
    restoreTransferStorage = RestoreTransferStorage(secureStorage);
    runLock = InMemoryBackupRunLock();
    scheduler = _FakeBackupScheduler();
    connectivity = _MockConnectivity();
    when(() => connectivity.checkConnectivity())
        .thenAnswer((_) async => [ConnectivityResult.wifi]);
    connectivityService = ConnectivityService(connectivity);
    clock = FakeDateService(DateTime.utc(2026, 12, 7, 12));
    errorHandler = ErrorHandler(AppLogger(output: (_) {}));
    ledgerNameService = LedgerNameService(
      db.ledgerNameDao,
      errorHandler: errorHandler,
    );
  });

  tearDown(() async {
    ledgerNameService.dispose();
    await authService.dispose();
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('Keep offline copy deletes cloud account, preserves balances/audit/unsynced payment & PIN, clears bindings, and forces explicit link for future account', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    final repo = buildRepository();

    final result = await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.keepOfflineCopy,
    );

    final outcome = result.getOrElse((l) => fail('Unexpected failure: $l'));
    expect(
      outcome,
      const AccountDeletionCompleted(
        localChoice: AccountDeletionLocalChoice.keepOfflineCopy,
        ledgerCleared: false,
      ),
    );
    expect(cloudService.requestCalls, 1);

    // Reopen database from disk to verify cold-restart durability.
    await db.close();
    db = AppDatabase(NativeDatabase(dbFile));

    final customers = await db.select(db.customers).get();
    final txs = await db.select(db.transactions).get();
    final audits = await db.select(db.transactionAuditLogs).get();
    expect(customers, hasLength(1));
    expect(customers.single.name, 'Ahmed Hassan');
    expect(customers.single.acknowledgedRevision, 0);
    expect(customers.single.syncedAt, isNull);

    expect(txs, hasLength(2));
    final credit = txs.firstWhere((t) => t.id == 'tx-credit-1');
    final unsyncedPayment = txs.firstWhere(
      (t) => t.id == 'tx-payment-unsynced',
    );
    expect(credit.amountPiasters, 50000);
    expect(unsyncedPayment.amountPiasters, 15000);
    expect(credit.acknowledgedRevision, 0);
    expect(unsyncedPayment.acknowledgedRevision, 0);

    expect(audits, hasLength(1));
    expect(audits.single.previousAmountPiasters, 40000);
    expect(audits.single.acknowledgedRevision, 0);

    // Verify customer balance (50000 - 15000 = 35000 piasters) stays intact.
    final balance =
        txs
            .where((t) => t.type == TransactionTypes.credit)
            .fold<int>(0, (s, t) => s + t.amountPiasters) -
        txs
            .where((t) => t.type == TransactionTypes.payment)
            .fold<int>(0, (s, t) => s + t.amountPiasters);
    expect(balance, 35000);

    // Session, owner bindings, device backup credentials, schedule, in-flight
    // batch, restore transfer, and ledger name are all cleared.
    expect(authService.currentUser, isNull);
    expect(authService.signOutCalls, 1);
    final restartedOwnerStorage = LedgerOwnerStorage(
      secureStorage,
      readDurableOwnerId: db.backupDao.readDurableOwnerId,
    );
    expect(await restartedOwnerStorage.readOwnerId(), isNull);
    expect(await db.backupDao.readDurableOwnerId(), isNull);
    expect(await db.backupDao.readDeviceId(), isNull);
    expect(
      await secureStorage.read(
        key: BackupDeviceStorage.secretKeyFor('device-1'),
      ),
      isNull,
    );
    expect(await db.backupDao.readInFlightBatch(), isNull);
    expect((await db.backupDao.readMetadata()).lastConfirmedAtIso, isNull);
    expect(await restoreTransferStorage.hasPendingTransfer(), isFalse);
    expect(await db.ledgerNameDao.readStoredRow(), isNull);
    expect(scheduler.cancelCalls, 1);
    expect(await pendingStorage.hasPendingDeletion(), isFalse);

    // Existing App Lock PIN stays intact protecting the retained copy.
    expect(
      await secureStorage.read(key: SecureStorageService.recordKey),
      pinRecordPayload,
    );

    // A future account (User B) cannot silently adopt or upload the retained
    // ledger — it MUST go through explicit AuthLinkConfirmationRequired.
    final sessionRepo = AuthSessionRepositoryImpl(
      authService,
      restartedOwnerStorage,
      db.customerDao.hasAnyCustomers,
      AuthErrorMapper(errorHandler),
    );
    final evalResult = await evaluateAuthenticatedUser(sessionRepo, _userB);
    final evalOutcome = evalResult.getOrElse((l) => fail('Unexpected: $l'));
    expect(
      evalOutcome,
      const AuthLinkConfirmationRequired(user: _userB, hasLocalData: true),
    );
  });

  test('Erase local ledger deletes cloud account, removes all matching local records and bindings, and keeps PIN intact', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    final repo = buildRepository();

    final result = await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
    );

    final outcome = result.getOrElse((l) => fail('Unexpected failure: $l'));
    expect(
      outcome,
      const AccountDeletionCompleted(
        localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
        ledgerCleared: true,
      ),
    );

    expect(await db.select(db.customers).get(), isEmpty);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.select(db.transactionAuditLogs).get(), isEmpty);
    expect(authService.currentUser, isNull);
    expect(await ownerStorage.readOwnerId(), isNull);
    expect(await db.backupDao.readDeviceId(), isNull);
    expect(
      await secureStorage.read(
        key: BackupDeviceStorage.secretKeyFor('device-1'),
      ),
      isNull,
    );
    expect(await restoreTransferStorage.hasPendingTransfer(), isFalse);
    expect(scheduler.cancelCalls, 1);
    expect(
      await secureStorage.read(key: SecureStorageService.recordKey),
      pinRecordPayload,
    );
  });

  test('Unconfirmed server result preserves local data and lost-response retry after cold restart completes the previously selected keep choice', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    cloudService.failNextRequestWithNetwork = true;
    cloudService.deleteOnServerBeforeNetworkDrop = true;

    final repo = buildRepository();
    final firstAttempt = await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.keepOfflineCopy,
    );

    final retryOutcome = firstAttempt.getOrElse((l) => fail('Unexpected: $l'));
    expect(retryOutcome, isA<AccountDeletionRequiresRetry>());

    // Unconfirmed server result MUST preserve all local rows, session, and owner.
    expect(await db.select(db.customers).get(), hasLength(1));
    expect(await db.select(db.transactions).get(), hasLength(2));
    expect(authService.currentUser, _userA);
    expect(await ownerStorage.readOwnerId(), _userA.id);
    expect(await pendingStorage.hasPendingDeletion(), isTrue);

    // Simulate cold restart (reopen DB + new repository instance).
    await db.close();
    db = AppDatabase(NativeDatabase(dbFile));
    final restartedRepo = buildRepository(database: db);

    // Retry without password succeeds because server status confirms deletion!
    final retryResult = await restartedRepo.retryPendingDeletion();
    final completed = retryResult.getOrElse((l) => fail('Unexpected: $l'));
    expect(
      completed,
      const AccountDeletionCompleted(
        localChoice: AccountDeletionLocalChoice.keepOfflineCopy,
        ledgerCleared: false,
      ),
    );
    expect(cloudService.statusCalls, 1);
    expect(await db.select(db.customers).get(), hasLength(1));
    expect(await db.select(db.transactions).get(), hasLength(2));
    expect(authService.currentUser, isNull);
    expect(await pendingStorage.hasPendingDeletion(), isFalse);
  });

  test('Lost-response retry after cold restart completes the previously selected erase choice', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    cloudService.failNextRequestWithNetwork = true;
    cloudService.deleteOnServerBeforeNetworkDrop = true;

    final repo = buildRepository();
    final firstAttempt = await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
    );
    expect(
      firstAttempt.getOrElse((l) => fail('Unexpected: $l')),
      isA<AccountDeletionRequiresRetry>(),
    );
    // Local rows still intact before confirmation!
    expect(await db.select(db.customers).get(), hasLength(1));

    // Cold restart and retry.
    await db.close();
    db = AppDatabase(NativeDatabase(dbFile));
    final restartedRepo = buildRepository(database: db);

    final retryResult = await restartedRepo.retryPendingDeletion();
    expect(
      retryResult.getOrElse((l) => fail('Unexpected: $l')),
      const AccountDeletionCompleted(
        localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
        ledgerCleared: true,
      ),
    );
    expect(await db.select(db.customers).get(), isEmpty);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await pendingStorage.hasPendingDeletion(), isFalse);
  });

  test('Crash after server deletion confirmation recovers offline on startup and finishes cleanup', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    final crashingRepo = buildRepository(
      afterServerConfirmedHook: (_) async {
        throw StateError('Simulated crash before local cleanup');
      },
    );

    final firstResult = await crashingRepo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
    );
    expect(firstResult.isLeft(), isTrue);

    // Persisted state is serverDeleted; local rows haven't been cleared yet.
    final pending = await pendingStorage.readPendingDeletion();
    expect(pending, isNotNull);
    expect(pending!.stage, PendingAccountDeletionStage.serverDeleted);
    expect(await db.select(db.customers).get(), hasLength(1));

    // Simulate offline cold restart.
    when(() => connectivity.checkConnectivity())
        .thenAnswer((_) async => [ConnectivityResult.none]);
    await db.close();
    db = AppDatabase(NativeDatabase(dbFile));
    final recoveredRepo = buildRepository(database: db);

    final recoveryResult = await recoveredRepo
        .recoverConfirmedPendingDeletionOnStartup();
    expect(
      recoveryResult.getOrElse((l) => fail('Unexpected: $l')),
      const AccountDeletionCompleted(
        localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
        ledgerCleared: true,
      ),
    );
    expect(await db.select(db.customers).get(), isEmpty);
    expect(await pendingStorage.hasPendingDeletion(), isFalse);
    expect(await secureStorage.read(key: LedgerOwnerStorage.ownerKey), isNull);
  });

  test('Guest ledger stays completely intact when an authenticated account is deleted', () async {
    await seedLedger(linkedOwnerId: null);
    final repo = buildRepository();

    final result = await repo.deleteAccount(
      password: 'correct-password',
      // Even if caller passes eraseLocalLedger, guest ledger must stay safe.
      localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
    );
    expect(
      result.getOrElse((l) => fail('Unexpected: $l')),
      const AccountDeletionCompleted(
        localChoice: AccountDeletionLocalChoice.none,
        ledgerCleared: false,
      ),
    );

    expect(await db.select(db.customers).get(), hasLength(1));
    expect(await db.select(db.transactions).get(), hasLength(2));
    expect(await db.select(db.transactionAuditLogs).get(), hasLength(1));
    expect(authService.currentUser, isNull);
  });

  test('Different linked account (User B) ledger, owner binding, device credentials, and pending restore stay intact when User A deletes account', () async {
    await seedLedger(linkedOwnerId: _userB.id);
    authService.user = _userA;
    final repo = buildRepository();

    final result = await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
    );
    expect(
      result.getOrElse((l) => fail('Unexpected: $l')),
      const AccountDeletionCompleted(
        localChoice: AccountDeletionLocalChoice.none,
        ledgerCleared: false,
      ),
    );

    expect(await db.select(db.customers).get(), hasLength(1));
    expect(await db.select(db.transactions).get(), hasLength(2));
    expect(await db.select(db.transactionAuditLogs).get(), hasLength(1));
    expect(await ownerStorage.readOwnerId(), _userB.id);
    expect(await db.backupDao.readDurableOwnerId(), _userB.id);
    expect(await db.backupDao.readDeviceId(), 'device-1');
    expect(
      await secureStorage.read(
        key: BackupDeviceStorage.secretKeyFor('device-1'),
      ),
      isNotNull,
    );
    expect(await restoreTransferStorage.hasPendingTransfer(), isTrue);
    expect(scheduler.cancelCalls, 0);
    expect(authService.currentUser, isNull);
  });

  test('In-flight backup lock blocks deletion, and pending deletion blocks backup eligibility & pre-commit acknowledgment', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    final repo = buildRepository();

    // 1. In-flight backup holding BackupRunLock blocks deletion.
    final activeBackupLease = await runLock.tryAcquire();
    expect(activeBackupLease, isNotNull);
    final busyResult = await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.keepOfflineCopy,
    );
    expect(
      busyResult.getOrElse((l) => fail('Unexpected: $l')),
      const AccountDeletionBlockedBusy(),
    );
    expect(cloudService.requestCalls, 0);
    await activeBackupLease!.release();

    // 2. While a pending deletion is recorded, DriftBackupLocalStore reports
    //    ineligible (blocked) and blocks acknowledgeBatch from committing.
    await pendingStorage.writePendingDeletion(
      PendingAccountDeletion(
        requestId: 'req-pending-1',
        confirmationToken: 't'.repeat(64),
        userId: _userA.id,
        email: _userA.email,
        localChoice: AccountDeletionLocalChoice.keepOfflineCopy,
        stage: PendingAccountDeletionStage.requestDispatched,
        recordedAt: clock.now(),
      ),
    );

    final backupStore = DriftBackupLocalStore(
      backupDao: db.backupDao,
      authService: authService,
      ownerStorage: ownerStorage,
      deviceStorage: deviceStorage,
      connectivityService: connectivityService,
      errorHandler: errorHandler,
      commitGate: commitGate,
      hasPendingAccountDeletion: pendingStorage.hasPendingDeletion,
    );

    final eligibility = (await backupStore.readEligibilityContext()).getOrElse(
      (l) => fail('Unexpected: $l'),
    );
    expect(eligibility.isRestoreTransferPending, isTrue);

    final ackResult = (await backupStore.acknowledgeBatch(
      BackupBatchAcknowledgment(
        batchId: 'batch-1',
        ownerUserId: _userA.id,
        deviceId: 'device-1',
        confirmedAt: clock.now(),
        customerRevisions: const {'cust-1': 2},
        transactionRevisions: const {'tx-payment-unsynced': 1},
        auditLogRevisions: const {},
      ),
      updateSchedule: (latest) => latest,
    )).getOrElse((l) => fail('Unexpected: $l'));

    expect(
      ackResult,
      isA<BackupAcknowledgmentBlocked>().having(
        (b) => b.reason,
        'reason',
        BackupIneligibilityReason.alreadyRunning,
      ),
    );
  });

  test('Receipt-write failure before server deletion preserves local ledger and retry completes local erasure', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    final repo = buildRepository();

    // Server fails to write pending receipt before deleteUser (HTTP 500 -> NetworkException).
    cloudService.failNextRequestWithNetwork = true;
    cloudService.deleteOnServerBeforeNetworkDrop = false;

    final first = await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
    );
    expect(
      first.getOrElse((l) => fail('Unexpected: $l')),
      isA<AccountDeletionRequiresRetry>().having(
        (r) => r.reason,
        'reason',
        AccountDeletionRetryReason.unconfirmedNetworkOrServer,
      ),
    );
    expect(await db.select(db.customers).get(), hasLength(1));

    // Retry re-checks status (notDeleted), re-dispatches with same request_id + token,
    // and completes local erasure once server confirms.
    final retried = await repo.retryPendingDeletion(
      password: 'correct-password',
    );
    expect(
      retried.getOrElse((l) => fail('Unexpected: $l')),
      const AccountDeletionCompleted(
        localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
        ledgerCleared: true,
      ),
    );
    expect(await db.select(db.customers).get(), isEmpty);
    expect(await pendingStorage.readPendingDeletion(), isNull);
  });

  test('Late retry after 24h expiry fails safely with confirmationExpired and keeps local ledger intact', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    final repo = buildRepository();

    // Ambiguous network drop (server receipt expires after 24h).
    cloudService.failNextRequestWithNetwork = true;
    cloudService.deleteOnServerBeforeNetworkDrop = false;
    final first = await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
    );
    expect(
      first.getOrElse((l) => fail('Unexpected: $l')),
      isA<AccountDeletionRequiresRetry>(),
    );

    // Advance clock past the 24-hour receipt window.
    clock.current = clock.current.add(const Duration(hours: 24, minutes: 1));

    final lateRetry = await repo.retryPendingDeletion(
      password: 'correct-password',
    );
    expect(
      lateRetry.getOrElse((l) => fail('Unexpected: $l')),
      isA<AccountDeletionRequiresRetry>().having(
        (r) => r.reason,
        'reason',
        AccountDeletionRetryReason.confirmationExpired,
      ),
    );
    // Local ledger MUST remain untouched when receipt has expired.
    expect(await db.select(db.customers).get(), hasLength(1));
    expect(await db.select(db.transactions).get(), hasLength(2));
    expect(await pendingStorage.readPendingDeletion(), isNotNull);

    // Cancelling the expired pending request clears only the stale marker.
    final cancelled = await repo.cancelPendingDeletion();
    expect(cancelled.getOrElse((l) => fail('Unexpected: $l')), isNull);
    expect(await pendingStorage.readPendingDeletion(), isNull);
    expect(await db.select(db.customers).get(), hasLength(1));
  });

  test('Replay with wrong confirmation token returns AuthFailure and leaves local ledger untouched', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    final repo = buildRepository();

    // Server already recorded req-1 with a different token.
    cloudService.serverDeletedRequests['req-wrong-token'] = 'a'.repeat(64);
    await pendingStorage.writePendingDeletion(
      PendingAccountDeletion(
        requestId: 'req-wrong-token',
        confirmationToken: 'b'.repeat(64),
        userId: _userA.id,
        email: _userA.email,
        localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
        stage: PendingAccountDeletionStage.requestDispatched,
        recordedAt: clock.now(),
      ),
    );

    final result = await repo.retryPendingDeletion();
    expect(result.isLeft(), isTrue);
    expect(result.getLeft().toNullable()?.errorCode, AppErrorCode.auth);
    expect(await db.select(db.customers).get(), hasLength(1));
  });

  test('Double deletion with same requestId + token is idempotent and completes local erasure once', () async {
    await seedLedger(linkedOwnerId: _userA.id);
    final repo = buildRepository();

    // Simulate response lost after server already completed deletion.
    cloudService.failNextRequestWithNetwork = true;
    cloudService.deleteOnServerBeforeNetworkDrop = true;
    await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
    );

    // Calling deleteAccount again for the same user honors the pending record
    // and confirms via status without invoking a second destructive delete.
    final second = await repo.deleteAccount(
      password: 'correct-password',
      localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
    );
    expect(
      second.getOrElse((l) => fail('Unexpected: $l')),
      const AccountDeletionCompleted(
        localChoice: AccountDeletionLocalChoice.eraseLocalLedger,
        ledgerCleared: true,
      ),
    );
    expect(cloudService.requestCalls, 1);
    expect(cloudService.statusCalls, 1);
    expect(await db.select(db.customers).get(), isEmpty);
  });
}

extension on String {
  String repeat(int count) => List.filled(count, this).join();
}
