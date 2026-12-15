// lib/data/local/bank_payment_tables.dart
import 'package:drift/drift.dart';

/// Address-book contacts imported from CSV or created in-app.
class ContactsTable extends Table {
  TextColumn get id => text().withLength(max: 36)();
  TextColumn get name => text().withLength(max: 200)();
  TextColumn get phone => text().withLength(max: 20)();
  TextColumn get altPhone => text().withLength(max: 20).nullable()();
  TextColumn get organization => text().withLength(max: 150).nullable()();
  TextColumn get upiId => text().withLength(max: 150).nullable()();
  TextColumn get linkedBeneficiaryId => text().withLength(max: 36).nullable()();
  TextColumn get linkedPartyId => text().withLength(max: 36).nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get syncedAt => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Bank beneficiaries table seeded from Word directory and editable in-app.
class BeneficiariesTable extends Table {
  TextColumn get id => text().withLength(max: 36)();
  TextColumn get beneficiaryName => text().withLength(max: 200)();
  TextColumn get nickName => text().withLength(max: 150)();
  TextColumn get accountNumber => text().withLength(max: 40)();
  TextColumn get ifscCode => text().withLength(max: 20).nullable()();
  TextColumn get bankName => text().withLength(max: 120).nullable()();
  TextColumn get upiId => text().withLength(max: 150).nullable()();
  TextColumn get phone => text().withLength(max: 20).nullable()();
  TextColumn get linkedPartyId => text().withLength(max: 36).nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get syncedAt => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Bank / UPI payment ledger rows linked to BeneficiariesTable and/or ContactsTable.
class BankPaymentsTable extends Table {
  TextColumn get id => text().withLength(max: 36)();
  TextColumn get beneficiaryId => text()
      .withLength(max: 36)
      .nullable()
      .references(BeneficiariesTable, #id)();
  TextColumn get contactId =>
      text().withLength(max: 36).nullable().references(ContactsTable, #id)();
  TextColumn get receiverName => text().withLength(max: 200).nullable()();
  TextColumn get receiverMobile => text().withLength(max: 20).nullable()();
  TextColumn get senderName => text().withLength(max: 200).nullable()();
  RealColumn get amount => real()();
  TextColumn get paymentDate => text().withLength(max: 10)(); // YYYY-MM-DD
  TextColumn get paymentTime => text().withLength(max: 8).nullable()();
  TextColumn get status => text()
      .withLength(max: 20)
      .withDefault(const Constant('pending'))(); // pending, done
  TextColumn get paymentChannel => text().withLength(max: 20).withDefault(
      const Constant('upi'))(); // upi, neft, rtgs, imps, bank_transfer, cash
  TextColumn get sourceApp => text().withLength(max: 30).nullable()();
  TextColumn get utrReference => text().withLength(max: 100).nullable()();
  TextColumn get upiIdUsed => text().withLength(max: 150).nullable()();
  TextColumn get screenshotPath => text().withLength(max: 500).nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get syncedAt => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
