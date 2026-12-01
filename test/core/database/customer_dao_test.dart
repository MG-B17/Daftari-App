import 'dart:async';

import 'package:daftariapp/core/database/app_database.dart';
import 'package:daftariapp/core/errors/app_exception.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late CustomerDao customers;
  late TransactionDao transactions;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    customers = database.customerDao;
    transactions = database.transactionDao;
  });

  tearDown(() => database.close());

  test(
    'joined balance stream updates on transaction and customer changes',
    () async {
      final customer = await customers.createCustomer(name: 'Live');
      final stream = StreamIterator(
        customers.watchCustomersWithBalances(id: customer.id),
      );
      expect(await stream.moveNext(), isTrue);
      expect(stream.current.single.balancePiasters, 0);
      await transactions.createTransaction(
        customerId: customer.id,
        type: TransactionTypes.credit,
        amountPiasters: 500,
      );
      expect(await stream.moveNext(), isTrue);
      expect(stream.current.single.balancePiasters, 500);
      await customers.softDeleteCustomer(customer.id);
      expect(await stream.moveNext(), isTrue);
      expect(stream.current, isEmpty);
      await stream.cancel();
    },
  );

  test('joined balances include zero and exclude deleted transactions and customers', () async {
    final first = await customers.createCustomer(name: 'First');
    final zero = await customers.createCustomer(name: 'Zero');
    final deleted = await customers.createCustomer(name: 'Deleted');
    await transactions.createTransaction(
      customerId: first.id,
      type: TransactionTypes.credit,
      amountPiasters: 1000,
    );
    await transactions.createTransaction(
      customerId: first.id,
      type: TransactionTypes.payment,
      amountPiasters: 300,
    );
    final removed = await transactions.createTransaction(
      customerId: first.id,
      type: TransactionTypes.credit,
      amountPiasters: 99,
    );
    await transactions.softDeleteTransaction(removed.id);
    await customers.softDeleteCustomer(deleted.id);
    final rows = await customers.watchCustomersWithBalances().first;
    expect(
      {for (final row in rows) row.customer.id: row.balancePiasters},
      {first.id: 700, zero.id: 0},
    );
    expect(
      (await customers.watchCustomersWithBalances(id: zero.id).first)
          .single
          .balancePiasters,
      0,
    );
    expect(
      await customers.watchCustomersWithBalances(id: deleted.id).first,
      isEmpty,
    );
  });

  test('creates and reads a customer with backup metadata', () async {
    final created = await customers.createCustomer(
      name: '  Ahmed Ali ',
      phone: ' 01000000000 ',
      notes: ' VIP ',
    );

    expect(created.id, isNotEmpty);
    expect(created.name, 'Ahmed Ali');
    expect(created.phone, '01000000000');
    expect(created.notes, 'VIP');
    expect(created.localRevision, 1);
    expect(created.deletedAt, isNull);
    expect(created.syncedAt, isNull);
    expect(await customers.getCustomerById(created.id), created);
  });

  test('rejects a blank customer name', () async {
    await expectLater(
      customers.createCustomer(name: '   '),
      throwsA(isA<ValidationException>()),
    );
    expect(await customers.getActiveCustomers(), isEmpty);
  });

  test(
    'lists active customers alphabetically and hides soft-deleted ones',
    () async {
      final zainab = await customers.createCustomer(name: 'Zainab');
      final ahmed = await customers.createCustomer(name: 'Ahmed');
      final mona = await customers.createCustomer(name: 'Mona');

      expect((await customers.getActiveCustomers()).map((c) => c.name), [
        'Ahmed',
        'Mona',
        'Zainab',
      ]);
      expect(await customers.watchActiveCustomers().first, hasLength(3));

      expect(await customers.softDeleteCustomer(mona.id), isTrue);
      expect((await customers.getActiveCustomers()).map((c) => c.name), [
        'Ahmed',
        'Zainab',
      ]);
      expect(await customers.getCustomerById(mona.id), isNull);
      expect(
        await customers.getCustomerById(mona.id, includeDeleted: true),
        isNotNull,
      );
      expect(zainab.deletedAt, isNull);
      expect(ahmed.deletedAt, isNull);
    },
  );

  test('searches active customers by name and phone', () async {
    await customers.createCustomer(name: 'Mona Hassan', phone: '01111111111');
    await customers.createCustomer(name: 'Ahmed Ali', phone: '01222222222');
    final deleted = await customers.createCustomer(
      name: 'Mona Deleted',
      phone: '01333333333',
    );
    await customers.softDeleteCustomer(deleted.id);

    expect((await customers.searchCustomers('mona')).map((c) => c.name), [
      'Mona Hassan',
    ]);
    expect((await customers.searchCustomers('012')).map((c) => c.name), [
      'Ahmed Ali',
    ]);
    expect((await customers.searchCustomers('  ')).map((c) => c.name), [
      'Ahmed Ali',
      'Mona Hassan',
    ]);
    expect(await customers.watchSearchCustomers('mona').first, hasLength(1));
  });

  test('update bumps localRevision and only edits active customers', () async {
    final created = await customers.createCustomer(
      name: 'Old Name',
      phone: '010',
    );

    expect(
      await customers.updateCustomer(
        id: created.id,
        name: ' New Name ',
        phone: '011',
        notes: 'updated',
      ),
      isTrue,
    );

    final updated = await customers.getCustomerById(created.id);
    expect(updated!.name, 'New Name');
    expect(updated.phone, '011');
    expect(updated.notes, 'updated');
    expect(updated.localRevision, created.localRevision + 1);
    expect(updated.updatedAt.isBefore(created.updatedAt), isFalse);

    await customers.softDeleteCustomer(created.id);
    expect(
      await customers.updateCustomer(id: created.id, name: 'Again'),
      isFalse,
    );
    final deleted = await customers.getCustomerById(
      created.id,
      includeDeleted: true,
    );
    expect(deleted!.name, 'New Name');
    expect(deleted.localRevision, created.localRevision + 2);
  });

  test('soft delete is idempotent and preserves revision history', () async {
    final created = await customers.createCustomer(name: 'Delete Me');

    expect(await customers.softDeleteCustomer(created.id), isTrue);
    final deleted = await customers.getCustomerById(
      created.id,
      includeDeleted: true,
    );
    expect(deleted!.deletedAt, isNotNull);
    expect(deleted.updatedAt, deleted.deletedAt);
    expect(deleted.localRevision, created.localRevision + 1);

    expect(await customers.softDeleteCustomer(created.id), isFalse);
    final unchanged = await customers.getCustomerById(
      created.id,
      includeDeleted: true,
    );
    expect(unchanged!.localRevision, deleted.localRevision);
    expect(unchanged.deletedAt, deleted.deletedAt);
  });

  test(
    'derived balance ignores soft-deleted transactions and customers',
    () async {
      final customer = await customers.createCustomer(name: 'Balanced');
      final other = await customers.createCustomer(name: 'Other');

      await transactions.createTransaction(
        customerId: customer.id,
        type: TransactionTypes.credit,
        amountPiasters: 15000,
      );
      final payment = await transactions.createTransaction(
        customerId: customer.id,
        type: TransactionTypes.payment,
        amountPiasters: 7000,
      );
      await transactions.createTransaction(
        customerId: customer.id,
        type: TransactionTypes.credit,
        amountPiasters: 5000,
      );

      expect(await customers.getCustomerBalance(customer.id), 13000);
      expect(await customers.watchCustomerBalance(customer.id).first, 13000);

      await transactions.softDeleteTransaction(payment.id);
      expect(await customers.getCustomerBalance(customer.id), 20000);

      await transactions.createTransaction(
        customerId: other.id,
        type: TransactionTypes.credit,
        amountPiasters: 999,
      );
      await customers.softDeleteCustomer(other.id);
      expect(await customers.getCustomerBalance(other.id), 0);
      expect(await customers.getCustomerBalance('missing'), 0);
    },
  );

  test(
    'dashboard totals only cover active customers and transactions',
    () async {
      expect(
        await customers.getDashboardTotals(),
        const DashboardTotals.empty(),
      );

      final first = await customers.createCustomer(name: 'First');
      final second = await customers.createCustomer(name: 'Second');
      final third = await customers.createCustomer(name: 'Third');

      await transactions.createTransaction(
        customerId: first.id,
        type: TransactionTypes.credit,
        amountPiasters: 12000,
      );
      await transactions.createTransaction(
        customerId: first.id,
        type: TransactionTypes.payment,
        amountPiasters: 2000,
      );
      await transactions.createTransaction(
        customerId: second.id,
        type: TransactionTypes.credit,
        amountPiasters: 4000,
      );
      final deletedTransaction = await transactions.createTransaction(
        customerId: second.id,
        type: TransactionTypes.credit,
        amountPiasters: 500,
      );
      await transactions.softDeleteTransaction(deletedTransaction.id);

      await transactions.createTransaction(
        customerId: third.id,
        type: TransactionTypes.credit,
        amountPiasters: 8000,
      );
      await customers.softDeleteCustomer(third.id);

      final totals = await customers.getDashboardTotals();
      expect(totals.activeCustomers, 2);
      expect(totals.totalCreditPiasters, 16000);
      expect(totals.totalPaymentPiasters, 2000);
      expect(totals.balancePiasters, 14000);
      expect(await customers.watchDashboardTotals().first, totals);
    },
  );

  group('active customer name uniqueness', () {
    test('rejects duplicate active names regardless of phone numbers and normalizes whitespace and case', () async {
      final original = await customers.createCustomer(
        name: 'أحمد علي',
        phone: '01012345678',
      );
      expect(original.name, 'أحمد علي');

      // Same phone, different phone, and blank phone all conflict.
      await expectLater(
        customers.createCustomer(name: 'أحمد علي', phone: '01012345678'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );
      await expectLater(
        customers.createCustomer(name: 'أحمد علي', phone: '01112345678'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );
      await expectLater(
        customers.createCustomer(name: 'أحمد علي'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );

      // Whitespace runs and surrounding spaces also conflict.
      await expectLater(
        customers.createCustomer(name: '  أحمد   علي  ', phone: '01212345678'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );
      await expectLater(
        customers.createCustomer(name: '\tأحمد\t\nعلي '),
        throwsA(isA<DuplicateCustomerNameException>()),
      );

      // Both blank phones also conflict.
      await customers.createCustomer(name: 'سارة حسن');
      await expectLater(
        customers.createCustomer(name: 'سارة حسن'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );
      await expectLater(
        customers.createCustomer(name: 'سارة حسن', phone: '01512345678'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );

      // Case-insensitive conflict while preserving display spelling.
      final mona = await customers.createCustomer(name: '  Mona  ');
      expect(mona.name, 'Mona');
      await expectLater(
        customers.createCustomer(name: 'mona'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );
      await expectLater(
        customers.createCustomer(name: 'MONA'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );

      // Arabic letters and diacritics are preserved as entered.
      final withoutHamza = await customers.createCustomer(name: 'احمد علي');
      final withDiacritics = await customers.createCustomer(
        name: 'أَحْمَد علي',
      );
      expect(withoutHamza.name, 'احمد علي');
      expect(withDiacritics.name, 'أَحْمَد علي');

      // Different names may share a phone number.
      final sharedPhone = await customers.createCustomer(
        name: 'محمود علي',
        phone: '01012345678',
      );
      expect(sharedPhone.phone, '01012345678');
    });

    test('keeps same name on profile edit and rejects conflicting rename without mutating row', () async {
      final ahmed = await customers.createCustomer(
        name: 'أحمد علي',
        phone: '01012345678',
        notes: 'old note',
      );
      final mona = await customers.createCustomer(
        name: 'Mona',
        phone: '01112345678',
        notes: 'initial',
      );

      // Keeping same name while changing phone and notes succeeds.
      expect(
        await customers.updateCustomer(
          id: ahmed.id,
          name: 'أحمد علي',
          phone: '01212345678',
          notes: 'new note',
        ),
        isTrue,
      );
      final editedAhmed = (await customers.getCustomerById(ahmed.id))!;
      expect(editedAhmed.name, 'أحمد علي');
      expect(editedAhmed.phone, '01212345678');
      expect(editedAhmed.notes, 'new note');
      expect(editedAhmed.localRevision, ahmed.localRevision + 1);

      // Renaming to another active customer's name fails cleanly.
      final beforeConflict = (await customers.getCustomerById(mona.id))!;
      await expectLater(
        customers.updateCustomer(
          id: mona.id,
          name: '  أحمد   علي  ',
          phone: '01500000000',
          notes: 'should not persist',
        ),
        throwsA(isA<DuplicateCustomerNameException>()),
      );

      final afterConflict = (await customers.getCustomerById(mona.id))!;
      expect(afterConflict.name, beforeConflict.name);
      expect(afterConflict.phone, beforeConflict.phone);
      expect(afterConflict.notes, beforeConflict.notes);
      expect(afterConflict.updatedAt, beforeConflict.updatedAt);
      expect(afterConflict.localRevision, beforeConflict.localRevision);
    });

    test(
      'two simultaneous creates produce one winner and one conflict',
      () async {
        final results = await Future.wait<Object>([
          customers
              .createCustomer(name: 'Mona', phone: '01011111111')
              .then<Object>((c) => c, onError: (Object e) => e),
          customers
              .createCustomer(name: '  mona  ', phone: '01022222222')
              .then<Object>((c) => c, onError: (Object e) => e),
        ]);

        final winners = results.whereType<Customer>().toList();
        final errors = results
            .whereType<Object>()
            .where((r) => r is! Customer)
            .toList();
        expect(winners, hasLength(1));
        expect(errors, [isA<DuplicateCustomerNameException>()]);

        final active = await customers.getActiveCustomers();
        expect(active, hasLength(1));
        expect(active.single.id, winners.single.id);
      },
    );

    test(
      'competing create and rename produce one winner and one conflict',
      () async {
        final existing = await customers.createCustomer(
          name: 'Original Name',
          phone: '01011111111',
          notes: 'keep me',
        );

        final results = await Future.wait<Object>([
          customers
              .createCustomer(name: 'أحمد علي', phone: '01022222222')
              .then<Object>((c) => c, onError: (Object e) => e),
          customers
              .updateCustomer(
                id: existing.id,
                name: '  أحمد   علي  ',
                phone: '01033333333',
                notes: 'renamed',
              )
              .then<Object>((ok) => ok, onError: (Object e) => e),
        ]);

        final createResult = results[0];
        final renameResult = results[1];
        final active = await customers.getActiveCustomers();
        final matches = active
            .where((c) => CustomerDao.normalizeName(c.name) == 'أحمد علي')
            .toList();
        expect(matches, hasLength(1));

        if (createResult is Customer) {
          expect(renameResult, isA<DuplicateCustomerNameException>());
          final untouched = (await customers.getCustomerById(existing.id))!;
          expect(untouched.name, existing.name);
          expect(untouched.phone, existing.phone);
          expect(untouched.notes, existing.notes);
          expect(untouched.updatedAt, existing.updatedAt);
          expect(untouched.localRevision, existing.localRevision);
          expect(active, hasLength(2));
        } else {
          expect(createResult, isA<DuplicateCustomerNameException>());
          expect(renameResult, isTrue);
          final renamed = (await customers.getCustomerById(existing.id))!;
          expect(renamed.name, 'أحمد   علي');
          expect(renamed.localRevision, existing.localRevision + 1);
          expect(active, hasLength(1));
        }
      },
    );

    test('competing renames for the same available name produce one winner and one conflict', () async {
      final first = await customers.createCustomer(
        name: 'First Customer',
        phone: '01011111111',
        notes: 'first note',
      );
      final second = await customers.createCustomer(
        name: 'Second Customer',
        phone: '01022222222',
        notes: 'second note',
      );

      final results = await Future.wait<Object>([
        customers
            .updateCustomer(
              id: first.id,
              name: 'Shared Target',
              phone: '01011111111',
              notes: 'first renamed',
            )
            .then<Object>((ok) => ok, onError: (Object e) => e),
        customers
            .updateCustomer(
              id: second.id,
              name: '  shared   target  ',
              phone: '01022222222',
              notes: 'second renamed',
            )
            .then<Object>((ok) => ok, onError: (Object e) => e),
      ]);

      final winners = results.where((r) => r == true).toList();
      final errors = results.where((r) => r != true).toList();
      expect(winners, hasLength(1));
      expect(errors, [isA<DuplicateCustomerNameException>()]);

      final afterFirst = (await customers.getCustomerById(first.id))!;
      final afterSecond = (await customers.getCustomerById(second.id))!;
      final active = await customers.getActiveCustomers();
      expect(
        active
            .where((c) => CustomerDao.normalizeName(c.name) == 'shared target')
            .toList(),
        hasLength(1),
      );

      if (results[0] == true) {
        expect(afterFirst.name, 'Shared Target');
        expect(afterFirst.localRevision, first.localRevision + 1);
        expect(afterSecond.name, second.name);
        expect(afterSecond.notes, second.notes);
        expect(afterSecond.updatedAt, second.updatedAt);
        expect(afterSecond.localRevision, second.localRevision);
      } else {
        expect(afterSecond.name, 'shared   target');
        expect(afterSecond.localRevision, second.localRevision + 1);
        expect(afterFirst.name, first.name);
        expect(afterFirst.notes, first.notes);
        expect(afterFirst.updatedAt, first.updatedAt);
        expect(afterFirst.localRevision, first.localRevision);
      }
    });

    test('preserves historical duplicates, allows notes-only edits and renaming, and frees name after archiving last holder', () async {
      final seededAt = DateTime.utc(2026, 1, 10, 9);
      await database
          .into(database.customers)
          .insert(
            CustomersCompanion(
              id: const Value('hist-1'),
              name: const Value('أحمد علي'),
              phone: const Value('01011111111'),
              notes: const Value('branch 1'),
              createdAt: Value(seededAt),
              updatedAt: Value(seededAt),
              localRevision: const Value(2),
            ),
          );
      await database
          .into(database.customers)
          .insert(
            CustomersCompanion(
              id: const Value('hist-2'),
              name: const Value('أحمد علي'),
              phone: const Value('01022222222'),
              notes: const Value('branch 2'),
              createdAt: Value(seededAt),
              updatedAt: Value(seededAt),
              localRevision: const Value(3),
            ),
          );
      await transactions.createTransaction(
        customerId: 'hist-1',
        type: TransactionTypes.credit,
        amountPiasters: 15000,
      );
      await transactions.createTransaction(
        customerId: 'hist-2',
        type: TransactionTypes.credit,
        amountPiasters: 45000,
      );
      await transactions.createTransaction(
        customerId: 'hist-2',
        type: TransactionTypes.payment,
        amountPiasters: 5000,
      );

      expect(await customers.getCustomerBalance('hist-1'), 15000);
      expect(await customers.getCustomerBalance('hist-2'), 40000);

      // Existing duplicates can be edited under their current name.
      expect(
        await customers.updateCustomer(
          id: 'hist-1',
          name: 'أحمد علي',
          phone: '01011111111',
          notes: 'branch 1 updated',
        ),
        isTrue,
      );
      final editedHist1 = (await customers.getCustomerById('hist-1'))!;
      expect(editedHist1.notes, 'branch 1 updated');
      expect(editedHist1.localRevision, 3);

      // Adding another customer with the same name fails.
      await expectLater(
        customers.createCustomer(name: 'أحمد علي'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );
      await expectLater(
        customers.createCustomer(name: '  أحمد   علي  '),
        throwsA(isA<DuplicateCustomerNameException>()),
      );

      // Renaming one duplicate to an available name succeeds.
      expect(
        await customers.updateCustomer(
          id: 'hist-1',
          name: 'أحمد علي فرع 1',
          phone: '01011111111',
          notes: 'branch 1 updated',
        ),
        isTrue,
      );
      expect(await customers.getCustomerBalance('hist-1'), 15000);
      expect(await customers.getCustomerBalance('hist-2'), 40000);

      // Name is still held by hist-2.
      await expectLater(
        customers.createCustomer(name: 'أحمد علي'),
        throwsA(isA<DuplicateCustomerNameException>()),
      );

      // Archiving the last remaining holder frees the name for reuse.
      expect(await customers.softDeleteCustomer('hist-2'), isTrue);
      final reused = await customers.createCustomer(
        name: 'أحمد علي',
        phone: '01099999999',
      );
      expect(reused.name, 'أحمد علي');
      expect(reused.id, isNot('hist-2'));
    });
  });
}
