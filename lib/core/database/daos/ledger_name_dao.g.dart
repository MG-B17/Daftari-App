// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger_name_dao.dart';

// ignore_for_file: type=lint
mixin _$LedgerNameDaoMixin on DatabaseAccessor<AppDatabase> {
  $LedgerNamesTable get ledgerNames => attachedDatabase.ledgerNames;
  LedgerNameDaoManager get managers => LedgerNameDaoManager(this);
}

class LedgerNameDaoManager {
  final _$LedgerNameDaoMixin _db;
  LedgerNameDaoManager(this._db);
  $$LedgerNamesTableTableManager get ledgerNames =>
      $$LedgerNamesTableTableManager(_db.attachedDatabase, _db.ledgerNames);
}
