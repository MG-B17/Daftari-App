import 'dart:async';
import 'dart:io';

import 'package:daftariapp/core/database/app_database.dart';
import 'package:daftariapp/core/errors/app_exception.dart';
import 'package:daftariapp/core/services/ledger_name/ledger_name_service.dart';
import 'package:daftariapp/features/auth/login/domain/usecases/sign_in_usecase.dart';
import 'package:daftariapp/features/auth/login/presentation/cubit/login_cubit.dart';
import 'package:daftariapp/features/auth/session/domain/entities/auth_session_event.dart';
import 'package:daftariapp/features/auth/session/domain/entities/auth_user.dart';
import 'package:daftariapp/features/auth/session/domain/usecases/confirm_ledger_link_usecase.dart';
import 'package:daftariapp/features/auth/session/domain/usecases/sign_out_usecase.dart';
import 'package:daftariapp/features/auth/session/presentation/cubit/auth_session_cubit.dart';
import 'package:daftariapp/features/auth/session/presentation/cubit/auth_session_state.dart';
import 'package:daftariapp/features/auth/sign_up/domain/usecases/sign_up_usecase.dart';
import 'package:daftariapp/features/auth/sign_up/presentation/cubit/sign_up_cubit.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../features/auth/auth_test_fakes.dart';

class _DelayedLedgerNameStore implements LedgerNameStore {
  String? storedAccountId;
  String? storedName;

  Future<void> Function(String accountId, String name)? onUpsert;
  Future<void> Function()? onClear;
  Future<void> Function(String accountId)? onDeleteForeign;
  Future<void> Function(String accountId)? onRead;

  final List<String> operations = [];

  @override
  Future<String?> readNameForAccount(String accountId) async {
    operations.add('read:$accountId');
    if (onRead != null) await onRead!(accountId);
    if (storedAccountId == accountId) return storedName;
    return null;
  }

  @override
  Future<void> upsertName({
    required String accountId,
    required String name,
  }) async {
    operations.add('upsert:$accountId:$name');
    if (onUpsert != null) await onUpsert!(accountId, name);
    storedAccountId = accountId;
    storedName = name;
  }

  @override
  Future<void> deleteForeignAccount(String accountId) async {
    operations.add('deleteForeign:$accountId');
    if (onDeleteForeign != null) await onDeleteForeign!(accountId);
    if (storedAccountId != null && storedAccountId != accountId) {
      storedAccountId = null;
      storedName = null;
    }
  }

  @override
  Future<void> clear() async {
    operations.add('clear');
    if (onClear != null) await onClear!();
    storedAccountId = null;
    storedName = null;
  }
}

void main() {
  group('LedgerNameService serialization and concurrency', () {
    test('allows reads only for the active authenticated account ID', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final service = LedgerNameService(db.ledgerNameDao);
      addTearDown(() async {
        service.dispose();
        await db.close();
      });

      await service.syncSession(
        status: LedgerNameSessionStatus.authenticated,
        accountId: 'user-a',
        suppliedName: '  بقالة الأمانة  ',
      );

      expect(service.currentLedgerName, 'بقالة الأمانة');
      expect(await service.readLedgerNameForAccount('user-a'), 'بقالة الأمانة');
      expect(await service.readLedgerNameForAccount('user-b'), isNull);
      expect(await service.readActiveLedgerName(), 'بقالة الأمانة');

      await service.syncSession(status: LedgerNameSessionStatus.hidden);
      expect(service.currentLedgerName, isNull);
      expect(await service.readLedgerNameForAccount('user-a'), isNull);
      expect(await service.readActiveLedgerName(), isNull);
    });

    test('delayed write for A completing after logout does not restore A name or row', () async {
      final store = _DelayedLedgerNameStore();
      final writeAStarted = Completer<void>();
      final releaseWriteA = Completer<void>();
      store.onUpsert = (accountId, name) async {
        if (accountId == 'user-a') {
          writeAStarted.complete();
          await releaseWriteA.future;
        }
      };

      final service = LedgerNameService(store);
      addTearDown(service.dispose);

      final signInA = service.syncSession(
        status: LedgerNameSessionStatus.authenticated,
        accountId: 'user-a',
        suppliedName: 'Shop A',
      );
      await writeAStarted.future;

      final logout = service.syncSession(
        status: LedgerNameSessionStatus.cleared,
      );
      expect(service.currentLedgerName, isNull);
      expect(service.activeAccountId, isNull);

      releaseWriteA.complete();
      await Future.wait([signInA, logout]);

      expect(service.currentLedgerName, isNull);
      expect(store.storedAccountId, isNull);
      expect(store.storedName, isNull);
      expect(store.operations, ['upsert:user-a:Shop A', 'clear']);
    });

    test('rapid A-to-B transition with delayed DB work never restores A or deletes B', () async {
      final store = _DelayedLedgerNameStore();
      final writeAStarted = Completer<void>();
      final releaseWriteA = Completer<void>();
      final clearStarted = Completer<void>();
      final releaseClear = Completer<void>();

      store.onUpsert = (accountId, name) async {
        if (accountId == 'user-a') {
          writeAStarted.complete();
          await releaseWriteA.future;
        }
      };
      store.onClear = () async {
        if (!clearStarted.isCompleted) clearStarted.complete();
        await releaseClear.future;
      };

      final service = LedgerNameService(store);
      addTearDown(service.dispose);

      // 1) A signs in and its DB write stalls.
      final workA = service.syncSession(
        status: LedgerNameSessionStatus.authenticated,
        accountId: 'user-a',
        suppliedName: 'Shop A',
      );
      await writeAStarted.future;

      // 2) A logs out (queued behind A's in-flight write), then B signs in rapidly.
      final workLogout = service.syncSession(
        status: LedgerNameSessionStatus.cleared,
      );
      final workB = service.syncSession(
        status: LedgerNameSessionStatus.authenticated,
        accountId: 'user-b',
        suppliedName: 'Shop B',
      );

      expect(service.activeAccountId, 'user-b');
      expect(service.currentLedgerName, 'Shop B');

      releaseWriteA.complete();
      releaseClear.complete();
      await Future.wait([workA, workLogout, workB]);

      expect(service.activeAccountId, 'user-b');
      expect(service.currentLedgerName, 'Shop B');
      expect(store.storedAccountId, 'user-b');
      expect(store.storedName, 'Shop B');
    });

    test('rapid A-to-B where B has no supplied name clears A row and never leaks A', () async {
      final store = _DelayedLedgerNameStore();
      final writeAStarted = Completer<void>();
      final releaseWriteA = Completer<void>();
      store.onUpsert = (accountId, name) async {
        if (accountId == 'user-a') {
          writeAStarted.complete();
          await releaseWriteA.future;
        }
      };

      final service = LedgerNameService(store);
      addTearDown(service.dispose);

      final workA = service.syncSession(
        status: LedgerNameSessionStatus.authenticated,
        accountId: 'user-a',
        suppliedName: 'Shop A',
      );
      await writeAStarted.future;

      final workB = service.syncSession(
        status: LedgerNameSessionStatus.authenticated,
        accountId: 'user-b',
        suppliedName: null,
      );
      expect(service.currentLedgerName, isNull);

      releaseWriteA.complete();
      await Future.wait([workA, workB]);

      expect(service.currentLedgerName, isNull);
      expect(store.storedAccountId, isNull);
      expect(store.storedName, isNull);
    });

    test('reconciles interrupted cleanup on session initialization', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      // Simulate a leftover row from an interrupted logout before restart.
      await db.ledgerNameDao.upsertName(
        accountId: 'user-a',
        name: 'Stale Shop A',
      );

      final service = LedgerNameService(db.ledgerNameDao);
      addTearDown(service.dispose);

      // Unresolved phase hides name without touching DB yet.
      await service.syncSession(status: LedgerNameSessionStatus.unresolved);
      expect(service.currentLedgerName, isNull);
      expect(await db.ledgerNameDao.readStoredRow(), isNotNull);

      // Session initializes as guest -> reconciles and clears leftover row.
      await service.syncSession(status: LedgerNameSessionStatus.cleared);
      expect(service.currentLedgerName, isNull);
      expect(await db.ledgerNameDao.readStoredRow(), isNull);
    });

    test('retries cleanup when a previous clear fails in SQLite', () async {
      final store = _DelayedLedgerNameStore()
        ..storedAccountId = 'user-a'
        ..storedName = 'Shop A';
      var clearAttempts = 0;
      store.onClear = () async {
        clearAttempts++;
        if (clearAttempts == 1) {
          throw const DatabaseException();
        }
      };

      final service = LedgerNameService(store);
      addTearDown(service.dispose);

      await service.syncSession(status: LedgerNameSessionStatus.cleared);
      expect(clearAttempts, 1);
      expect(service.currentLedgerName, isNull);
      expect(store.storedName, 'Shop A');

      // Repeating the signed-out state must retry cleanup and delete the row.
      await service.syncSession(status: LedgerNameSessionStatus.cleared);
      expect(clearAttempts, 2);
      expect(store.storedAccountId, isNull);
      expect(store.storedName, isNull);
    });
  });

  group('App-level AuthSessionCubit + LedgerNameService lifecycle', () {
    late Directory tempDir;
    late File dbFile;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp(
        'daftari_ledger_name_auth_test_',
      );
      dbFile = File('${tempDir.path}${Platform.pathSeparator}daftari.sqlite');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    AuthSessionCubit createSession(
      FakeAuthBackend backend,
      LedgerNameService ledgerNameService,
    ) => AuthSessionCubit(
      backend,
      SignOutUseCase(backend),
      ConfirmLedgerLinkUseCase(backend),
      ledgerNameService: ledgerNameService,
    );

    test('login, offline restore, failed logout, successful logout with dashboard unmounted, and restart reconciliation', () async {
      final db1 = AppDatabase(NativeDatabase(dbFile));
      final ledgerName1 = LedgerNameService(db1.ledgerNameDao);

      // Seed existing ledger data + durable owner binding to verify logout preserves all of them.
      final customer = await db1.customerDao.createCustomer(name: 'عم علي');
      await db1.transactionDao.createTransaction(
        customerId: customer.id,
        type: TransactionTypes.credit,
        amountPiasters: 20000,
        note: 'زيت',
      );
      await db1.backupDao.claimOrReadDurableOwnerId(testUserA.id);

      final backend1 = FakeAuthBackend();
      final session1 = createSession(backend1, ledgerName1);
      final loginCubit = LoginCubit(
        SignInUseCase(backend1, backend1),
        session1,
      );

      await session1.initialize();
      expect(ledgerName1.currentLedgerName, isNull);

      // Sign in on unlinked ledger -> pending link confirmation hides name & does not persist.
      await loginCubit.signIn(email: testUserA.email, password: 'password1');
      expect(session1.state.status, AuthStatus.linkConfirmationRequired);
      await ledgerName1.pendingWork;
      expect(ledgerName1.currentLedgerName, isNull);
      expect(await db1.ledgerNameDao.readStoredRow(), isNull);

      // Confirm ledger link -> authenticated, upserts and exposes name.
      await session1.confirmLedgerLink(confirmed: true);
      expect(session1.state.status, AuthStatus.authenticated);
      expect(ledgerName1.currentLedgerName, 'Al-Amana Grocery');
      final storedAfterLogin = await db1.ledgerNameDao.readStoredRow();
      expect(storedAfterLogin?.accountId, testUserA.id);
      expect(storedAfterLogin?.name, 'Al-Amana Grocery');

      await loginCubit.close();
      await session1.close();
      ledgerName1.dispose();
      await backend1.dispose();
      await db1.close();

      // Simulate cold restart offline where restored AuthUser has null shopName.
      final db2 = AppDatabase(NativeDatabase(dbFile));
      final ledgerName2 = LedgerNameService(db2.ledgerNameDao);
      final offlineUserA = const AuthUser(
        id: 'user-a',
        email: 'owner@shop.com',
        shopName: null,
        emailVerified: true,
      );
      final backend2 = FakeAuthBackend(
        currentUser: offlineUserA,
        linkedUserId: testUserA.id,
      );
      final session2 = createSession(backend2, ledgerName2);

      // Before initialize: hidden.
      expect(ledgerName2.currentLedgerName, isNull);

      await session2.initialize();
      expect(session2.state.status, AuthStatus.authenticated);
      expect(ledgerName2.currentLedgerName, 'Al-Amana Grocery');

      // Failed logout preserves authenticated state, visible name, and DB row.
      backend2.signOutResult = const Left(testAuthFailure);
      await session2.signOut();
      expect(session2.state.status, AuthStatus.authenticated);
      expect(ledgerName2.currentLedgerName, 'Al-Amana Grocery');
      expect(
        (await db2.ledgerNameDao.readStoredRow())?.name,
        'Al-Amana Grocery',
      );

      // Successful logout hides line and deletes stored row, preserving ledger data & owner binding.
      backend2.signOutResult = const Right(null);
      await session2.signOut();
      expect(session2.state.status, AuthStatus.unauthenticated);
      expect(ledgerName2.currentLedgerName, isNull);
      expect(await db2.ledgerNameDao.readStoredRow(), isNull);
      expect(backend2.linkedUserId, testUserA.id);
      expect(await db2.backupDao.readDurableOwnerId(), testUserA.id);
      expect(await db2.customerDao.getCustomerById(customer.id), isNotNull);
      expect(
        await db2.transactionDao.getCustomerTransactions(customer.id),
        hasLength(1),
      );

      await session2.close();
      ledgerName2.dispose();
      await backend2.dispose();
      await db2.close();

      // Cold restart after logout: row remains absent and header stays empty.
      final db3 = AppDatabase(NativeDatabase(dbFile));
      final ledgerName3 = LedgerNameService(db3.ledgerNameDao);
      final backend3 = FakeAuthBackend(linkedUserId: testUserA.id);
      final session3 = createSession(backend3, ledgerName3);

      await session3.initialize();
      expect(session3.state.status, AuthStatus.unauthenticated);
      expect(ledgerName3.currentLedgerName, isNull);
      expect(await db3.ledgerNameDao.readStoredRow(), isNull);

      await session3.close();
      ledgerName3.dispose();
      await backend3.dispose();
      await db3.close();
    });

    test('hides name during email verification and password recovery, and clears on session loss', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final ledgerName = LedgerNameService(db.ledgerNameDao);
      final backend = FakeAuthBackend(
        currentUser: testUserA,
        linkedUserId: testUserA.id,
      );
      final session = createSession(backend, ledgerName);
      final signUpCubit = SignUpCubit(SignUpUseCase(backend, backend), session);
      addTearDown(() async {
        await signUpCubit.close();
        await session.close();
        ledgerName.dispose();
        await backend.dispose();
        await db.close();
      });

      await session.initialize();
      expect(ledgerName.currentLedgerName, 'Al-Amana Grocery');

      // Password recovery hides name without deleting cached row until cancelled.
      backend.events.add(const AuthSessionPasswordRecovery(testUserA));
      await Future<void>.delayed(Duration.zero);
      expect(session.state.status, AuthStatus.passwordRecovery);
      expect(ledgerName.currentLedgerName, isNull);

      // Session loss clears both visible name and DB row.
      backend.events.add(const AuthSessionSignedOut());
      await Future<void>.delayed(Duration.zero);
      await ledgerName.pendingWork;
      expect(session.state.status, AuthStatus.unauthenticated);
      expect(ledgerName.currentLedgerName, isNull);
      expect(await db.ledgerNameDao.readStoredRow(), isNull);

      // Newly registered user awaiting confirmation sees no ledger name.
      await signUpCubit.signUp(
        shopName: 'Pending Shop',
        email: testUnverifiedUser.email,
        password: 'password1',
      );
      await ledgerName.pendingWork;
      expect(session.state.status, AuthStatus.emailVerificationRequired);
      expect(ledgerName.currentLedgerName, isNull);
      expect(await db.ledgerNameDao.readStoredRow(), isNull);
    });

    test('preserves cached ledger name across startup and auth stream errors until session resolves and deletes it on sign out', () async {
      final db = AppDatabase(NativeDatabase.memory());
      await db.ledgerNameDao.upsertName(
        accountId: testUserA.id,
        name: 'Al-Amana Grocery',
      );
      final ledgerName = LedgerNameService(db.ledgerNameDao);
      final backend = FakeAuthBackend(linkedUserId: testUserA.id)
        ..currentUserOverride = const Left(testAuthFailure);
      final session = createSession(backend, ledgerName);
      addTearDown(() async {
        await session.close();
        ledgerName.dispose();
        await backend.dispose();
        await db.close();
      });

      // 1) Startup lookup fails -> hidden, cached row preserved.
      await session.initialize();
      expect(session.state.initialized, isTrue);
      expect(session.state.status, AuthStatus.unauthenticated);
      expect(ledgerName.currentLedgerName, isNull);
      final preservedAfterStartup = await db.ledgerNameDao.readStoredRow();
      expect(preservedAfterStartup?.accountId, testUserA.id);
      expect(preservedAfterStartup?.name, 'Al-Amana Grocery');

      // 2) Auth stream emits a second error before restoration -> still hidden,
      //    cached row still preserved.
      backend.events.add(const AuthSessionFailure(testAuthFailure));
      await Future<void>.delayed(Duration.zero);
      await ledgerName.pendingWork;
      expect(session.state.status, AuthStatus.unauthenticated);
      expect(session.state.feedback, AuthFeedback.authError);
      expect(ledgerName.currentLedgerName, isNull);
      final preservedAfterStreamError = await db.ledgerNameDao.readStoredRow();
      expect(preservedAfterStreamError?.accountId, testUserA.id);
      expect(preservedAfterStreamError?.name, 'Al-Amana Grocery');

      // 3) Same account restores offline (shopName == null) -> cached name reappears.
      backend.currentUserOverride = null;
      const offlineUserA = AuthUser(
        id: 'user-a',
        email: 'owner@shop.com',
        shopName: null,
        emailVerified: true,
      );
      backend.currentUser = offlineUserA;
      backend.events.add(const AuthSessionSignedIn(offlineUserA));
      await Future<void>.delayed(Duration.zero);
      await ledgerName.pendingWork;
      expect(session.state.status, AuthStatus.authenticated);
      expect(ledgerName.currentLedgerName, 'Al-Amana Grocery');

      // 4) Confirmed sign out hides the name and deletes the stored row.
      await session.signOut();
      expect(session.state.status, AuthStatus.unauthenticated);
      expect(ledgerName.currentLedgerName, isNull);
      expect(await db.ledgerNameDao.readStoredRow(), isNull);
    });
  });
}
