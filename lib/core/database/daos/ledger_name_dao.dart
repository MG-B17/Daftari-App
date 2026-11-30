import 'package:drift/drift.dart';

import '../../errors/app_exception.dart';
import '../../services/ledger_name/ledger_name_service.dart';
import '../app_database.dart';
import 'dao_support.dart';

part 'ledger_name_dao.g.dart';

/// Persists the account-scoped display ledger name in SQLite.
@DriftAccessor(tables: [LedgerNames])
class LedgerNameDao extends DatabaseAccessor<AppDatabase>
    with _$LedgerNameDaoMixin
    implements LedgerNameStore {
  LedgerNameDao(super.db);

  static const _singletonRowId = 1;

  /// Reads the raw stored row regardless of account.
  Future<LedgerNameRow?> readStoredRow() => runDatabaseOperation(
    () => (select(
      ledgerNames,
    )..where((row) => row.id.equals(_singletonRowId))).getSingleOrNull(),
  );

  @override
  Future<String?> readNameForAccount(String accountId) =>
      runDatabaseOperation(() async {
        final trimmedAccountId = trimmedOrNull(accountId);
        if (trimmedAccountId == null) return null;
        final row =
            await (select(ledgerNames)..where(
                  (row) =>
                      row.id.equals(_singletonRowId) &
                      row.accountId.equals(trimmedAccountId),
                ))
                .getSingleOrNull();
        return trimmedOrNull(row?.name);
      });

  @override
  Future<void> upsertName({required String accountId, required String name}) =>
      runDatabaseOperation(() async {
        final trimmedAccountId = trimmedOrNull(accountId);
        final trimmedName = trimmedOrNull(name);
        if (trimmedAccountId == null || trimmedName == null) {
          throw const ValidationException();
        }
        await into(ledgerNames).insertOnConflictUpdate(
          LedgerNamesCompanion(
            id: const Value(_singletonRowId),
            accountId: Value(trimmedAccountId),
            name: Value(trimmedName),
          ),
        );
      });

  @override
  Future<void> deleteForeignAccount(String accountId) =>
      runDatabaseOperation(() async {
        final trimmedAccountId = trimmedOrNull(accountId);
        if (trimmedAccountId == null) {
          await delete(ledgerNames).go();
          return;
        }
        await (delete(
          ledgerNames,
        )..where((row) => row.accountId.equals(trimmedAccountId).not())).go();
      });

  @override
  Future<void> clear() => runDatabaseOperation(() => delete(ledgerNames).go());
}
