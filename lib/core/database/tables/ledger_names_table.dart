import 'package:drift/drift.dart';

/// Persisted display ledger name for the currently active signed-in account.
///
/// Constrained to a single row (`id = 1`) holding both the trimmed ledger name
/// and its owning account ID so stale or foreign-account values cannot be
/// served.
@DataClassName('LedgerNameRow')
class LedgerNames extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  TextColumn get accountId => text()();

  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (id = 1)',
    'CHECK (length(trim(account_id)) > 0)',
    'CHECK (length(trim(name)) > 0)',
  ];
}
