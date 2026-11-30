import 'dart:io';

import 'package:daftariapp/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Minimal Drift database initializing a real SQLite file at schemaVersion 2
/// with existing ledger data and backup tables prior to the v3 migration.
class _V2FixtureDatabase extends GeneratedDatabase {
  _V2FixtureDatabase(super.executor);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('''
        CREATE TABLE customers (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          phone TEXT NULL,
          notes TEXT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          local_revision INTEGER NOT NULL DEFAULT 1,
          acknowledged_revision INTEGER NOT NULL DEFAULT 0,
          synced_at INTEGER NULL
        )
      ''');
      await customStatement(
        'CREATE INDEX idx_customers_deleted_at ON customers (deleted_at)',
      );
      await customStatement(
        'CREATE INDEX idx_customers_name ON customers (name)',
      );
      await customStatement('''
        CREATE TABLE transactions (
          id TEXT NOT NULL PRIMARY KEY,
          customer_id TEXT NOT NULL REFERENCES customers (id) ON DELETE RESTRICT,
          type TEXT NOT NULL,
          amount_piasters INTEGER NOT NULL,
          note TEXT NULL,
          transaction_date INTEGER NOT NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          local_revision INTEGER NOT NULL DEFAULT 1,
          acknowledged_revision INTEGER NOT NULL DEFAULT 0,
          synced_at INTEGER NULL,
          CHECK (type IN ('credit', 'payment')),
          CHECK (amount_piasters > 0)
        )
      ''');
      await customStatement(
        'CREATE INDEX idx_transactions_customer_id ON transactions (customer_id)',
      );
      await customStatement(
        'CREATE INDEX idx_transactions_deleted_at ON transactions (deleted_at)',
      );
      await customStatement(
        'CREATE INDEX idx_transactions_transaction_date ON transactions (transaction_date)',
      );
      await customStatement(
        'CREATE INDEX idx_transactions_customer_deleted ON transactions (customer_id, deleted_at)',
      );
      await customStatement('''
        CREATE TABLE transaction_audit_logs (
          id TEXT NOT NULL PRIMARY KEY,
          transaction_id TEXT NOT NULL REFERENCES transactions (id) ON DELETE RESTRICT,
          action TEXT NOT NULL,
          previous_type TEXT NOT NULL,
          previous_amount_piasters INTEGER NOT NULL,
          previous_note TEXT NULL,
          previous_transaction_date INTEGER NOT NULL,
          created_at INTEGER NOT NULL,
          local_revision INTEGER NOT NULL DEFAULT 1,
          acknowledged_revision INTEGER NOT NULL DEFAULT 0,
          synced_at INTEGER NULL
        )
      ''');
      await customStatement(
        'CREATE INDEX idx_transaction_audit_logs_transaction_id ON transaction_audit_logs (transaction_id)',
      );
      await customStatement('''
        CREATE TABLE backup_metadata (
          id INTEGER NOT NULL DEFAULT 1 PRIMARY KEY,
          schedule TEXT NULL,
          last_confirmed_at_iso TEXT NULL,
          next_due_at_iso TEXT NULL,
          is_device_active INTEGER NOT NULL DEFAULT 1 CHECK (is_device_active IN (0, 1)),
          CHECK (id = 1),
          CHECK (schedule IS NULL OR schedule IN ('daily', 'weekly', 'monthly')),
          CHECK ((schedule IS NULL AND next_due_at_iso IS NULL) OR (schedule IS NOT NULL AND next_due_at_iso IS NOT NULL))
        )
      ''');
      await customStatement('''
        CREATE TABLE backup_in_flight_batches (
          id INTEGER NOT NULL DEFAULT 1 PRIMARY KEY,
          batch_id TEXT NOT NULL,
          owner_user_id TEXT NOT NULL,
          device_id TEXT NOT NULL,
          captured_at_iso TEXT NOT NULL,
          payload_json TEXT NOT NULL,
          CHECK (id = 1),
          CHECK (length(trim(batch_id)) > 0),
          CHECK (length(trim(owner_user_id)) > 0),
          CHECK (length(trim(device_id)) > 0)
        )
      ''');
      await customStatement('''
        CREATE TABLE backup_device_identities (
          id INTEGER NOT NULL DEFAULT 1 PRIMARY KEY,
          device_id TEXT NOT NULL,
          CHECK (id = 1),
          CHECK (length(trim(device_id)) > 0)
        )
      ''');
      await customStatement(
        'CREATE TABLE IF NOT EXISTS backup_ledger_owner ('
        'id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1), '
        'owner_user_id TEXT NOT NULL'
        ')',
      );
    },
  );
}

void main() {
  late Directory tempDirectory;
  late File databaseFile;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'daftari_ledger_name_migration_test_',
    );
    databaseFile = File(
      '${tempDirectory.path}${Platform.pathSeparator}daftari_v2.sqlite',
    );
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test(
    'fresh v3 install creates ledger_names and persists trimmed values',
    () async {
      final db = AppDatabase(NativeDatabase(databaseFile));
      try {
        final version = await db
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(version.data['user_version'], 3);

        expect(await db.ledgerNameDao.readStoredRow(), isNull);

        await db.ledgerNameDao.upsertName(
          accountId: '  user-a  ',
          name: '  بقالة الأمانة  ',
        );

        final row = await db.ledgerNameDao.readStoredRow();
        expect(row, isNotNull);
        expect(row!.accountId, 'user-a');
        expect(row.name, 'بقالة الأمانة');

        expect(
          await db.ledgerNameDao.readNameForAccount('user-a'),
          'بقالة الأمانة',
        );
        expect(await db.ledgerNameDao.readNameForAccount('user-b'), isNull);

        await db.ledgerNameDao.clear();
        expect(await db.ledgerNameDao.readStoredRow(), isNull);
      } finally {
        await db.close();
      }
    },
  );

  test('upgrades schema v2 to v3, preserves existing ledger data and adds ledger_names', () async {
    final epoch = DateTime.utc(2026, 11, 20, 10).millisecondsSinceEpoch ~/ 1000;

    final v2 = _V2FixtureDatabase(NativeDatabase(databaseFile));
    try {
      await v2.customStatement(
        '''
          INSERT INTO customers (id, name, phone, notes, created_at, updated_at, deleted_at, local_revision, acknowledged_revision, synced_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''',
        [
          'cust-1',
          'عم علي',
          '01001234567',
          null,
          epoch,
          epoch,
          null,
          2,
          1,
          null,
        ],
      );
      await v2.customStatement(
        '''
          INSERT INTO transactions (id, customer_id, type, amount_piasters, note, transaction_date, created_at, updated_at, deleted_at, local_revision, acknowledged_revision, synced_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''',
        [
          'tx-1',
          'cust-1',
          'credit',
          20000,
          'سكر وزيت',
          epoch,
          epoch,
          epoch,
          null,
          1,
          1,
          epoch,
        ],
      );
      await v2.customStatement(
        'INSERT INTO backup_ledger_owner (id, owner_user_id) VALUES (1, ?)',
        ['user-a'],
      );
      await v2.customStatement(
        'INSERT INTO backup_device_identities (id, device_id) VALUES (1, ?)',
        ['device-1'],
      );

      final v2Version = await v2
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(v2Version.data['user_version'], 2);
    } finally {
      await v2.close();
    }

    final upgraded = AppDatabase(NativeDatabase(databaseFile));
    try {
      final version = await upgraded
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.data['user_version'], 3);

      final fkPragma = await upgraded
          .customSelect('PRAGMA foreign_keys')
          .getSingle();
      expect(fkPragma.data['foreign_keys'], 1);

      final customer = await upgraded.customerDao.getCustomerById('cust-1');
      expect(customer, isNotNull);
      expect(customer!.name, 'عم علي');

      final tx = await upgraded.transactionDao.getTransactionById('tx-1');
      expect(tx, isNotNull);
      expect(tx!.amountPiasters, 20000);
      expect(tx.note, 'سكر وزيت');

      expect(await upgraded.backupDao.readDurableOwnerId(), 'user-a');
      expect(await upgraded.backupDao.readDeviceId(), 'device-1');

      expect(await upgraded.ledgerNameDao.readStoredRow(), isNull);
      await upgraded.ledgerNameDao.upsertName(
        accountId: 'user-a',
        name: 'Al-Amana Grocery',
      );
      expect(
        await upgraded.ledgerNameDao.readNameForAccount('user-a'),
        'Al-Amana Grocery',
      );
    } finally {
      await upgraded.close();
    }
  });
}
