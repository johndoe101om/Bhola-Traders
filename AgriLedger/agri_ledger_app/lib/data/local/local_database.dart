// lib/data/local/local_database.dart
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift_sqflite/drift_sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'employee_tables.dart';
export 'employee_tables.dart';
import 'bank_payment_tables.dart';
export 'bank_payment_tables.dart';

part 'local_database.g.dart';

// ── TABLE DEFINITIONS ────────────────────────────────────────────────

class PartiesTable extends Table {
  TextColumn get id => text().withLength(max: 36)();
  TextColumn get name => text().withLength(max: 200)();
  TextColumn get partyType => text().withLength(max: 20)();
  TextColumn get phone => text().withLength(max: 15).nullable()();
  TextColumn get village => text().withLength(max: 100).nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get syncedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class TransactionsTable extends Table {
  TextColumn get id => text().withLength(max: 36)();
  TextColumn get partyId =>
      text().withLength(max: 36).references(PartiesTable, #id)();
  TextColumn get txnType => text().withLength(max: 20)();
  TextColumn get commodity => text().withLength(max: 20).nullable()();
  RealColumn get quantityKg => real().nullable()();
  RealColumn get ratePerKg => real().nullable()();
  RealColumn get amount => real()();
  TextColumn get direction => text().withLength(max: 5)();
  TextColumn get paymentMode =>
      text().withLength(max: 10).withDefault(const Constant('cash'))();
  TextColumn get notes => text().nullable()();
  TextColumn get voiceRaw => text().nullable()();
  TextColumn get entryDate => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get syncedAt => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class BagMovementsTable extends Table {
  TextColumn get id => text().withLength(max: 36)();
  TextColumn get partyId =>
      text().withLength(max: 36).references(PartiesTable, #id)();
  TextColumn get movement => text().withLength(max: 10)();
  IntColumn get quantity => integer()();
  TextColumn get linkedTxnId => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get entryDate => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  TextColumn get syncedAt => text().nullable()();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncQueueTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text().withLength(max: 30)();
  TextColumn get entityId => text().withLength(max: 36)();
  TextColumn get operation => text().withLength(max: 10)();
  TextColumn get payload => text()();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get createdAt => text()();
}

// ── DATABASE CLASS ───────────────────────────────────────────────────

@DriftDatabase(tables: [
  PartiesTable,
  TransactionsTable,
  BagMovementsTable,
  SyncQueueTable,
  EmployeesTable,
  AttendancesTable,
  EmployeePaymentsTable,
  ContactsTable,
  BeneficiariesTable,
  BankPaymentsTable,
])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(employeesTable);
            await m.createTable(attendancesTable);
            await m.createTable(employeePaymentsTable);
          }
          if (from < 3) {
            // Add is_deleted column for soft-delete support in bag_movements
            await m.addColumn(bagMovementsTable, bagMovementsTable.isDeleted);
          }
          if (from < 4) {
            await m.createTable(beneficiariesTable);
            await m.createTable(bankPaymentsTable);
          }
          if (from < 5) {
            await m.createTable(contactsTable);
            if (from >= 4) {
              // Preserve v4 payment rows while relaxing beneficiaryId to nullable and adding contact/receiver/sender columns
              await m.alterTable(
                TableMigration(
                  bankPaymentsTable,
                  newColumns: [
                    bankPaymentsTable.contactId,
                    bankPaymentsTable.receiverName,
                    bankPaymentsTable.receiverMobile,
                    bankPaymentsTable.senderName,
                  ],
                ),
              );
            }
          }
          if (from < 6) {
            await m.addColumn(employeesTable, employeesTable.leftDate);
            await m.addColumn(employeesTable, employeesTable.leaveReason);
            await m.addColumn(employeesTable, employeesTable.isDeleted);
          }
        },
      );

  // ──────────────────────────────────────────────────────────────────
  // PARTY OPERATIONS
  // ──────────────────────────────────────────────────────────────────

  Future<List<PartiesTableData>> getAllParties({
    String? type,
    String? search,
  }) {
    var query = select(partiesTable)..where((p) => p.isActive.equals(true));

    if (type != null) {
      query.where((p) => p.partyType.equals(type));
    }
    if (search != null && search.isNotEmpty) {
      final s = '%$search%';
      query.where((p) => p.name.like(s) | p.village.like(s) | p.phone.like(s));
    }
    return (query..orderBy([(p) => OrderingTerm.asc(p.name)])).get();
  }

  Stream<List<PartiesTableData>> watchAllParties({String? type}) {
    var query = select(partiesTable)
      ..where((p) => p.isActive.equals(true))
      ..orderBy([(p) => OrderingTerm.asc(p.name)]);
    if (type != null) query.where((p) => p.partyType.equals(type));
    return query.watch();
  }

  Future<PartiesTableData?> getPartyById(String id) =>
      (select(partiesTable)..where((p) => p.id.equals(id))).getSingleOrNull();

  Stream<PartiesTableData?> watchPartyById(String id) =>
      (select(partiesTable)..where((p) => p.id.equals(id))).watchSingleOrNull();

  Future<void> upsertParty(PartiesTableCompanion party) =>
      into(partiesTable).insertOnConflictUpdate(party);

  Future<int> updatePartyById(String id, PartiesTableCompanion party) =>
      (update(partiesTable)..where((p) => p.id.equals(id))).write(party);

  Future<void> softDeleteParty(String id) =>
      (update(partiesTable)..where((p) => p.id.equals(id)))
          .write(PartiesTableCompanion(
        isActive: const Value(false),
        syncedAt: const Value(null),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ));

  // ──────────────────────────────────────────────────────────────────
  // TRANSACTION OPERATIONS
  // ──────────────────────────────────────────────────────────────────

  Future<List<TransactionsTableData>> getTransactionsForParty(String partyId) =>
      (select(transactionsTable)
            ..where(
                (t) => t.partyId.equals(partyId) & t.isDeleted.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.entryDate)]))
          .get();

  Stream<List<TransactionsTableData>> watchTransactionsForParty(
          String partyId) =>
      (select(transactionsTable)
            ..where(
                (t) => t.partyId.equals(partyId) & t.isDeleted.equals(false))
            ..orderBy([
              (t) => OrderingTerm.desc(t.entryDate),
              (t) => OrderingTerm.desc(t.createdAt),
            ]))
          .watch();

  Future<TransactionsTableData?> getTransactionById(String id) =>
      (select(transactionsTable)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Stream<List<TransactionsTableData>> watchRecentTransactions(
          {int limit = 30}) =>
      (select(transactionsTable)
            ..where((t) => t.isDeleted.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(limit))
          .watch();

  Future<List<TransactionsTableData>> getTransactions({
    String? partyId,
    String? txnType,
    DateTime? from,
    DateTime? to,
    int limit = 50,
    int offset = 0,
  }) {
    var query = select(transactionsTable)
      ..where((t) => t.isDeleted.equals(false));
    if (partyId != null) query.where((t) => t.partyId.equals(partyId));
    if (txnType != null) query.where((t) => t.txnType.equals(txnType));
    if (from != null) {
      query.where((t) => t.entryDate
          .isBiggerOrEqualValue(from.toIso8601String().substring(0, 10)));
    }
    if (to != null) {
      query.where((t) => t.entryDate
          .isSmallerOrEqualValue(to.toIso8601String().substring(0, 10)));
    }
    query.orderBy([(t) => OrderingTerm.desc(t.entryDate)]);
    query.limit(limit, offset: offset);
    return query.get();
  }

  Future<void> upsertTransaction(TransactionsTableCompanion txn) =>
      into(transactionsTable).insertOnConflictUpdate(txn);

  Future<int> updateTransactionById(
          String id, TransactionsTableCompanion txn) =>
      (update(transactionsTable)..where((t) => t.id.equals(id))).write(txn);

  Future<void> softDeleteTransaction(String id) =>
      (update(transactionsTable)..where((t) => t.id.equals(id)))
          .write(TransactionsTableCompanion(
        isDeleted: const Value(true),
        syncedAt: const Value(null),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ));

  // ──────────────────────────────────────────────────────────────────
  // BALANCE (computed locally — no stored balance column)
  // ──────────────────────────────────────────────────────────────────

  Future<double> getBalanceForParty(String partyId) async {
    final txns = await (select(transactionsTable)
          ..where((t) => t.partyId.equals(partyId) & t.isDeleted.equals(false)))
        .get();
    double balance = 0.0;
    for (final t in txns) {
      balance += t.direction == 'in' ? t.amount : -t.amount;
    }
    return balance;
  }

  // ──────────────────────────────────────────────────────────────────
  // BAG OPERATIONS
  // ──────────────────────────────────────────────────────────────────

  Future<List<BagMovementsTableData>> getBagMovementsForParty(String partyId) =>
      (select(bagMovementsTable)
            ..where(
                (b) => b.partyId.equals(partyId) & b.isDeleted.equals(false))
            ..orderBy([(b) => OrderingTerm.desc(b.entryDate)]))
          .get();

  Stream<List<BagMovementsTableData>> watchBagMovementsForParty(
          String partyId) =>
      (select(bagMovementsTable)
            ..where(
                (b) => b.partyId.equals(partyId) & b.isDeleted.equals(false))
            ..orderBy([
              (b) => OrderingTerm.desc(b.entryDate),
              (b) => OrderingTerm.desc(b.createdAt),
            ]))
          .watch();

  Future<int> getBagsOutstandingForParty(String partyId) async {
    final rows = await (select(bagMovementsTable)
          ..where((b) => b.partyId.equals(partyId) & b.isDeleted.equals(false)))
        .get();
    int bags = 0;
    for (final b in rows) {
      bags += b.movement == 'given' ? b.quantity : -b.quantity;
    }
    return bags;
  }

  Future<int> getTotalOutstandingBags() async {
    final rows = await (select(bagMovementsTable)
          ..where((b) => b.isDeleted.equals(false)))
        .get();
    int bags = 0;
    for (final b in rows) {
      bags += b.movement == 'given' ? b.quantity : -b.quantity;
    }
    return bags;
  }

  Stream<List<BagMovementsTableData>> watchRecentBagMovements(
          {int limit = 30}) =>
      (select(bagMovementsTable)
            ..where((b) => b.isDeleted.equals(false))
            ..orderBy([(b) => OrderingTerm.desc(b.createdAt)])
            ..limit(limit))
          .watch();

  Future<void> upsertBagMovement(BagMovementsTableCompanion bag) =>
      into(bagMovementsTable).insertOnConflictUpdate(bag);

  Future<int> updateBagMovementById(
          String id, BagMovementsTableCompanion bag) =>
      (update(bagMovementsTable)..where((b) => b.id.equals(id))).write(bag);

  /// Soft-delete a bag movement locally (sets isDeleted = true).
  Future<void> softDeleteBagMovement(String id) =>
      (update(bagMovementsTable)..where((b) => b.id.equals(id)))
          .write(BagMovementsTableCompanion(
        isDeleted: const Value(true),
        syncedAt: const Value(null),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ));

  /// Hard-delete a bag movement (only for local cleanup, not sync).
  Future<void> deleteBagMovement(String id) =>
      (delete(bagMovementsTable)..where((b) => b.id.equals(id))).go();

  /// Remove all sync queue entries for a given entity to prevent
  /// stale pushes from resurrecting deleted/edited records.
  Future<void> removeSyncQueueItemsForEntity(
          String entityType, String entityId) =>
      (delete(syncQueueTable)
            ..where((s) =>
                s.entityType.equals(entityType) & s.entityId.equals(entityId)))
          .go();

  // ──────────────────────────────────────────────────────────────────
  // TODAY'S SUMMARY
  // ──────────────────────────────────────────────────────────────────

  Future<Map<String, double>> getTodaySummary() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final txns = await (select(transactionsTable)
          ..where((t) => t.entryDate.equals(today) & t.isDeleted.equals(false)))
        .get();

    double purchaseTotal = 0, saleTotal = 0, cashIn = 0, cashOut = 0;
    for (final t in txns) {
      switch (t.txnType) {
        case 'purchase':
          purchaseTotal += t.amount;
        case 'sale':
          saleTotal += t.amount;
        case 'cash_in':
          cashIn += t.amount;
        case 'cash_out':
          cashOut += t.amount;
      }
    }
    return {
      'purchase': purchaseTotal,
      'sale': saleTotal,
      'cash_in': cashIn,
      'cash_out': cashOut,
      'net': (saleTotal + cashIn) - (purchaseTotal + cashOut),
    };
  }

  // ──────────────────────────────────────────────────────────────────
  // SYNC QUEUE
  // ──────────────────────────────────────────────────────────────────

  Future<void> addToSyncQueue({
    required String entityType,
    required String entityId,
    required String operation,
    required String payload,
  }) =>
      into(syncQueueTable).insert(SyncQueueTableCompanion.insert(
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payload: payload,
        createdAt: DateTime.now().toIso8601String(),
      ));

  Future<List<SyncQueueTableData>> getPendingSyncItems() =>
      (select(syncQueueTable)
            ..orderBy([(s) => OrderingTerm.asc(s.id)])
            ..limit(50))
          .get();

  Future<List<SyncQueueTableData>> getAllPendingSyncItems() =>
      (select(syncQueueTable)..orderBy([(s) => OrderingTerm.asc(s.id)])).get();

  Future<void> incrementSyncRetry(int id) async {
    final row = await (select(syncQueueTable)..where((s) => s.id.equals(id)))
        .getSingleOrNull();
    if (row == null) return;
    await (update(syncQueueTable)..where((s) => s.id.equals(id)))
        .write(SyncQueueTableCompanion(retryCount: Value(row.retryCount + 1)));
  }

  Future<int> getPendingSyncCount() =>
      (select(syncQueueTable)).get().then((r) => r.length);

  Future<void> removeSyncItem(int id) =>
      (delete(syncQueueTable)..where((s) => s.id.equals(id))).go();

  Future<void> clearAllSyncQueue() => delete(syncQueueTable).go();

  Stream<int> watchPendingSyncCount() =>
      (select(syncQueueTable)).watch().map((r) => r.length);

  // ──────────────────────────────────────────────────────────────────
  // EMPLOYEE OPERATIONS
  // ──────────────────────────────────────────────────────────────────

  Future<List<EmployeesTableData>> getAllEmployees({
    String? type,
    String? search,
    bool includeInactive = false,
    bool onlyLeft = false,
  }) {
    var query = select(employeesTable)..where((e) => e.isDeleted.equals(false));

    if (onlyLeft) {
      query.where((e) => e.isActive.equals(false));
    } else if (!includeInactive) {
      query.where((e) => e.isActive.equals(true));
    }

    if (type != null && type.isNotEmpty) {
      query.where((e) => e.employeeType.equals(type));
    }
    if (search != null && search.isNotEmpty) {
      final s = '%$search%';
      query.where((e) =>
          e.name.like(s) |
          e.phone.like(s) |
          e.employeeType.like(s) |
          e.teamGroup.like(s));
    }
    if (onlyLeft) {
      query.orderBy([
        (e) => OrderingTerm.desc(e.leftDate),
        (e) => OrderingTerm.asc(e.name),
      ]);
    } else {
      query.orderBy([(e) => OrderingTerm.asc(e.name)]);
    }
    return query.get();
  }

  Stream<List<EmployeesTableData>> watchAllEmployees({String? type}) {
    var query = select(employeesTable)
      ..where((e) => e.isActive.equals(true) & e.isDeleted.equals(false))
      ..orderBy([(e) => OrderingTerm.asc(e.name)]);
    if (type != null && type.isNotEmpty) {
      query.where((e) => e.employeeType.equals(type));
    }
    return query.watch();
  }

  Stream<List<EmployeesTableData>> watchLeftEmployees() =>
      (select(employeesTable)
            ..where((e) => e.isActive.equals(false) & e.isDeleted.equals(false))
            ..orderBy([
              (e) => OrderingTerm.desc(e.leftDate),
              (e) => OrderingTerm.asc(e.name),
            ]))
          .watch();

  Future<EmployeesTableData?> getEmployeeById(String id) =>
      (select(employeesTable)..where((e) => e.id.equals(id))).getSingleOrNull();

  Stream<EmployeesTableData?> watchEmployeeById(String id) =>
      (select(employeesTable)
            ..where((e) => e.id.equals(id) & e.isDeleted.equals(false)))
          .watchSingleOrNull();

  Future<void> upsertEmployee(EmployeesTableCompanion employee) =>
      into(employeesTable).insertOnConflictUpdate(employee);

  Future<int> updateEmployeeById(String id, EmployeesTableCompanion employee) =>
      (update(employeesTable)..where((e) => e.id.equals(id))).write(employee);

  Future<void> markEmployeeLeft(
    String id, {
    required String leftDate,
    String? leaveReason,
  }) =>
      (update(employeesTable)..where((e) => e.id.equals(id)))
          .write(EmployeesTableCompanion(
        isActive: const Value(false),
        leftDate: Value(leftDate),
        leaveReason: Value(leaveReason),
        isDeleted: const Value(false),
        syncedAt: const Value(null),
        updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
      ));

  Future<void> rejoinEmployee(
    String id, {
    double? dailyWageRate,
    String? notes,
  }) =>
      (update(employeesTable)..where((e) => e.id.equals(id)))
          .write(EmployeesTableCompanion(
        isActive: const Value(true),
        leftDate: const Value(null),
        leaveReason: const Value(null),
        isDeleted: const Value(false),
        dailyWageRate:
            dailyWageRate != null ? Value(dailyWageRate) : const Value.absent(),
        notes: notes != null ? Value(notes) : const Value.absent(),
        syncedAt: const Value(null),
        updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
      ));

  Future<void> softDeleteEmployee(String id) =>
      (update(employeesTable)..where((e) => e.id.equals(id)))
          .write(EmployeesTableCompanion(
        isActive: const Value(false),
        isDeleted: const Value(true),
        syncedAt: const Value(null),
        updatedAt: Value(DateTime.now().toUtc().toIso8601String()),
      ));

  // ──────────────────────────────────────────────────────────────────
  // ATTENDANCE OPERATIONS
  // ──────────────────────────────────────────────────────────────────

  Future<List<AttendancesTableData>> getAttendanceForDate(String dateStr) =>
      (select(attendancesTable)..where((a) => a.attendanceDate.equals(dateStr)))
          .get();

  Future<List<AttendancesTableData>> getAttendanceInRange({
    String? employeeId,
    required String from,
    required String to,
  }) {
    var query = select(attendancesTable)
      ..where((a) =>
          a.attendanceDate.isBiggerOrEqualValue(from) &
          a.attendanceDate.isSmallerOrEqualValue(to));
    if (employeeId != null && employeeId.isNotEmpty) {
      query.where((a) => a.employeeId.equals(employeeId));
    }
    query.orderBy([(a) => OrderingTerm.asc(a.attendanceDate)]);
    return query.get();
  }

  Stream<List<AttendancesTableData>> watchAttendanceForDate(String dateStr) =>
      (select(attendancesTable)..where((a) => a.attendanceDate.equals(dateStr)))
          .watch();

  Future<List<AttendancesTableData>> getAttendanceForEmployee(
    String employeeId, {
    String? from,
    String? to,
  }) {
    var query = select(attendancesTable)
      ..where((a) => a.employeeId.equals(employeeId));
    if (from != null) {
      query.where((a) => a.attendanceDate.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      query.where((a) => a.attendanceDate.isSmallerOrEqualValue(to));
    }
    query.orderBy([(a) => OrderingTerm.desc(a.attendanceDate)]);
    return query.get();
  }

  Stream<List<AttendancesTableData>> watchAttendanceForEmployee(
          String employeeId) =>
      (select(attendancesTable)
            ..where((a) => a.employeeId.equals(employeeId))
            ..orderBy([(a) => OrderingTerm.desc(a.attendanceDate)]))
          .watch();

  Future<AttendancesTableData?> getAttendanceByEmployeeAndDate(
          String employeeId, String dateStr) =>
      (select(attendancesTable)
            ..where((a) =>
                a.employeeId.equals(employeeId) &
                a.attendanceDate.equals(dateStr))
            ..limit(1))
          .getSingleOrNull();

  Future<void> upsertAttendance(AttendancesTableCompanion attendance) =>
      into(attendancesTable).insertOnConflictUpdate(attendance);

  Future<int> updateAttendanceById(
          String id, AttendancesTableCompanion attendance) =>
      (update(attendancesTable)..where((a) => a.id.equals(id)))
          .write(attendance);

  Future<void> deleteAttendance(String id) =>
      (delete(attendancesTable)..where((a) => a.id.equals(id))).go();

  // ──────────────────────────────────────────────────────────────────
  // EMPLOYEE PAYMENT OPERATIONS
  // ──────────────────────────────────────────────────────────────────

  Future<List<EmployeePaymentsTableData>> getPaymentsForEmployee(
    String employeeId, {
    String? from,
    String? to,
  }) {
    var query = select(employeePaymentsTable)
      ..where((p) => p.employeeId.equals(employeeId));
    if (from != null) {
      query.where((p) => p.paymentDate.isBiggerOrEqualValue(from));
    }
    if (to != null) query.where((p) => p.paymentDate.isSmallerOrEqualValue(to));
    query.orderBy([(p) => OrderingTerm.desc(p.paymentDate)]);
    return query.get();
  }

  Future<List<EmployeePaymentsTableData>> getAllPaymentsInRange({
    String? from,
    String? to,
  }) {
    var query = select(employeePaymentsTable);
    if (from != null) {
      query.where((p) => p.paymentDate.isBiggerOrEqualValue(from));
    }
    if (to != null) query.where((p) => p.paymentDate.isSmallerOrEqualValue(to));
    query.orderBy([(p) => OrderingTerm.desc(p.paymentDate)]);
    return query.get();
  }

  Stream<List<EmployeePaymentsTableData>> watchPaymentsForEmployee(
          String employeeId) =>
      (select(employeePaymentsTable)
            ..where((p) => p.employeeId.equals(employeeId))
            ..orderBy([(p) => OrderingTerm.desc(p.paymentDate)]))
          .watch();

  Future<EmployeePaymentsTableData?> getEmployeePaymentById(String id) =>
      (select(employeePaymentsTable)..where((p) => p.id.equals(id)))
          .getSingleOrNull();

  Future<void> upsertEmployeePayment(EmployeePaymentsTableCompanion payment) =>
      into(employeePaymentsTable).insertOnConflictUpdate(payment);

  Future<int> updateEmployeePaymentById(
          String id, EmployeePaymentsTableCompanion payment) =>
      (update(employeePaymentsTable)..where((p) => p.id.equals(id)))
          .write(payment);

  Future<void> deleteEmployeePayment(String id) =>
      (delete(employeePaymentsTable)..where((p) => p.id.equals(id))).go();

  // ──────────────────────────────────────────────────────────────────
  // WORKFORCE & WAGE ANALYTICS (computed locally)
  // ──────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getTodayWorkforceStats() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final employees = await (select(employeesTable)
          ..where((e) => e.isActive.equals(true) & e.isDeleted.equals(false)))
        .get();
    final attendances = await (select(attendancesTable)
          ..where((a) => a.attendanceDate.equals(today)))
        .get();

    final attMap = {for (final a in attendances) a.employeeId: a};

    int presentCount = 0;
    int absentCount = 0;
    int halfDayCount = 0;
    int overtimeCount = 0;
    double wagesToday = 0.0;

    for (final emp in employees) {
      final att = attMap[emp.id];
      if (att != null) {
        switch (att.status) {
          case 'present':
            presentCount++;
            wagesToday += emp.dailyWageRate;
            break;
          case 'absent':
            absentCount++;
            break;
          case 'half_day':
            halfDayCount++;
            wagesToday += (emp.dailyWageRate * 0.5);
            break;
          case 'overtime':
            overtimeCount++;
            final otHours = att.overtimeHours ?? 2.0;
            final hourlyRate =
                emp.dailyWageRate > 0 ? (emp.dailyWageRate / 8.0) * 1.5 : 0.0;
            wagesToday += emp.dailyWageRate + (otHours * hourlyRate);
            break;
        }
      }
    }

    final markedCount =
        presentCount + absentCount + halfDayCount + overtimeCount;
    final notMarkedCount = employees.length - markedCount;

    return {
      'total': employees.length,
      'present': presentCount,
      'absent': absentCount,
      'half_day': halfDayCount,
      'overtime': overtimeCount,
      'not_marked': notMarkedCount > 0 ? notMarkedCount : 0,
      'wages': wagesToday,
    };
  }

  Future<Map<String, dynamic>> getEmployeeLedgerSummary(
      String employeeId) async {
    final emp = await getEmployeeById(employeeId);
    if (emp == null) {
      return {
        'daysPresent': 0,
        'halfDays': 0,
        'overtimeDays': 0,
        'grossEarned': 0.0,
        'totalPaid': 0.0,
        'balance': 0.0
      };
    }

    final attList = await (select(attendancesTable)
          ..where((a) => a.employeeId.equals(employeeId)))
        .get();
    final payList = await (select(employeePaymentsTable)
          ..where((p) => p.employeeId.equals(employeeId)))
        .get();

    int daysPresent = 0;
    int halfDays = 0;
    int overtimeDays = 0;
    double grossEarned = 0.0;

    for (final a in attList) {
      if (a.status == 'present') {
        daysPresent++;
        grossEarned += emp.dailyWageRate;
      } else if (a.status == 'half_day') {
        halfDays++;
        grossEarned += (emp.dailyWageRate * 0.5);
      } else if (a.status == 'overtime') {
        overtimeDays++;
        final otHours = a.overtimeHours ?? 2.0;
        final hourlyRate =
            emp.dailyWageRate > 0 ? (emp.dailyWageRate / 8.0) * 1.5 : 0.0;
        grossEarned += emp.dailyWageRate + (otHours * hourlyRate);
      }
    }

    double totalPaid = 0.0;
    for (final p in payList) {
      if (p.paymentType == 'deduction') {
        totalPaid -= p.amount;
      } else {
        totalPaid += p.amount;
      }
    }

    return {
      'daysPresent': daysPresent,
      'halfDays': halfDays,
      'overtimeDays': overtimeDays,
      'grossEarned': grossEarned,
      'totalPaid': totalPaid,
      'balance': grossEarned - totalPaid,
    };
  }

  // ──────────────────────────────────────────────────────────────────
  // BANK BENEFICIARY OPERATIONS
  // ──────────────────────────────────────────────────────────────────

  Future<List<BeneficiariesTableData>> getAllBeneficiaries({String? search}) {
    final query = select(beneficiariesTable)
      ..where((b) => b.isActive.equals(true) & b.isDeleted.equals(false));
    if (search != null && search.isNotEmpty) {
      final s = '%$search%';
      query.where((b) =>
          b.beneficiaryName.like(s) |
          b.nickName.like(s) |
          b.accountNumber.like(s) |
          b.bankName.like(s));
    }
    query.orderBy([(b) => OrderingTerm.asc(b.nickName)]);
    return query.get();
  }

  Stream<List<BeneficiariesTableData>> watchAllBeneficiaries() =>
      (select(beneficiariesTable)
            ..where((b) => b.isActive.equals(true) & b.isDeleted.equals(false))
            ..orderBy([(b) => OrderingTerm.asc(b.nickName)]))
          .watch();

  Future<BeneficiariesTableData?> getBeneficiaryById(String id) =>
      (select(beneficiariesTable)..where((b) => b.id.equals(id)))
          .getSingleOrNull();

  Future<BeneficiariesTableData?> getBeneficiaryByAccountNumber(
          String accountNumber) =>
      (select(beneficiariesTable)
            ..where((b) =>
                b.accountNumber.equals(accountNumber) &
                b.isDeleted.equals(false)))
          .getSingleOrNull();

  Future<void> upsertBeneficiary(BeneficiariesTableCompanion entry) =>
      into(beneficiariesTable).insertOnConflictUpdate(entry);

  Future<int> updateBeneficiaryById(
          String id, BeneficiariesTableCompanion entry) =>
      (update(beneficiariesTable)..where((b) => b.id.equals(id))).write(entry);

  Future<void> softDeleteBeneficiary(String id) =>
      (update(beneficiariesTable)..where((b) => b.id.equals(id)))
          .write(BeneficiariesTableCompanion(
        isActive: const Value(false),
        isDeleted: const Value(true),
        syncedAt: const Value(null),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ));

  Future<void> insertBeneficiariesIgnoreDuplicates(
      List<BeneficiariesTableCompanion> items) async {
    if (items.isEmpty) return;
    await batch((b) {
      b.insertAll(beneficiariesTable, items, mode: InsertMode.insertOrIgnore);
    });
  }

  Future<void> fillMissingBeneficiaryPhone(String id, String phone) =>
      (update(beneficiariesTable)
            ..where((b) => b.id.equals(id) & b.phone.isNull()))
          .write(BeneficiariesTableCompanion(phone: Value(phone)));

  // ──────────────────────────────────────────────────────────────────
  // CONTACTS OPERATIONS
  // ──────────────────────────────────────────────────────────────────

  Future<List<ContactsTableData>> getAllContacts({String? search}) {
    final query = select(contactsTable)
      ..where((c) => c.isActive.equals(true) & c.isDeleted.equals(false));
    if (search != null && search.isNotEmpty) {
      final s = '%$search%';
      query.where((c) =>
          c.name.like(s) |
          c.phone.like(s) |
          c.altPhone.like(s) |
          c.organization.like(s));
    }
    query.orderBy([(c) => OrderingTerm.asc(c.name)]);
    return query.get();
  }

  Stream<List<ContactsTableData>> watchAllContacts() => (select(contactsTable)
        ..where((c) => c.isActive.equals(true) & c.isDeleted.equals(false))
        ..orderBy([(c) => OrderingTerm.asc(c.name)]))
      .watch();

  Future<ContactsTableData?> getContactById(String id) =>
      (select(contactsTable)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<ContactsTableData?> getContactByPhone(String phone) =>
      (select(contactsTable)
            ..where((c) =>
                (c.phone.equals(phone) | c.altPhone.equals(phone)) &
                c.isDeleted.equals(false))
            ..limit(1))
          .getSingleOrNull();

  Future<void> upsertContact(ContactsTableCompanion entry) =>
      into(contactsTable).insertOnConflictUpdate(entry);

  Future<int> updateContactById(String id, ContactsTableCompanion entry) =>
      (update(contactsTable)..where((c) => c.id.equals(id))).write(entry);

  Future<void> softDeleteContact(String id) =>
      (update(contactsTable)..where((c) => c.id.equals(id)))
          .write(ContactsTableCompanion(
        isActive: const Value(false),
        isDeleted: const Value(true),
        syncedAt: const Value(null),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ));

  Future<void> insertContactsIgnoreDuplicates(
      List<ContactsTableCompanion> items) async {
    if (items.isEmpty) return;
    await batch((b) {
      b.insertAll(contactsTable, items, mode: InsertMode.insertOrIgnore);
    });
  }

  // ──────────────────────────────────────────────────────────────────
  // BANK PAYMENT TRANSACTIONS
  // ──────────────────────────────────────────────────────────────────

  Future<void> upsertBankPayment(BankPaymentsTableCompanion payment) =>
      into(bankPaymentsTable).insertOnConflictUpdate(payment);

  Future<int> updateBankPaymentById(
          String id, BankPaymentsTableCompanion payment) =>
      (update(bankPaymentsTable)..where((p) => p.id.equals(id))).write(payment);

  Future<BankPaymentsTableData?> getBankPaymentById(String id) =>
      (select(bankPaymentsTable)..where((p) => p.id.equals(id)))
          .getSingleOrNull();

  Future<BankPaymentsTableData?> getBankPaymentByUtr(String utr) =>
      (select(bankPaymentsTable)
            ..where(
                (p) => p.utrReference.equals(utr) & p.isDeleted.equals(false))
            ..limit(1))
          .getSingleOrNull();

  Stream<List<BankPaymentsTableData>> watchAllBankPayments() =>
      (select(bankPaymentsTable)
            ..where((p) => p.isDeleted.equals(false))
            ..orderBy([
              (p) => OrderingTerm.desc(p.paymentDate),
              (p) => OrderingTerm.desc(p.createdAt),
            ]))
          .watch();

  Future<List<BankPaymentsTableData>> getAllBankPayments() =>
      (select(bankPaymentsTable)
            ..where((p) => p.isDeleted.equals(false))
            ..orderBy([
              (p) => OrderingTerm.desc(p.paymentDate),
              (p) => OrderingTerm.desc(p.createdAt),
            ]))
          .get();

  Stream<List<BankPaymentsTableData>> watchBankPaymentsForBeneficiary(
          String beneficiaryId) =>
      (select(bankPaymentsTable)
            ..where((p) =>
                p.beneficiaryId.equals(beneficiaryId) &
                p.isDeleted.equals(false))
            ..orderBy([
              (p) => OrderingTerm.desc(p.paymentDate),
              (p) => OrderingTerm.desc(p.createdAt),
            ]))
          .watch();

  Future<BankPaymentsTableData?> getLastBankPaymentForBeneficiary(
          String beneficiaryId) =>
      (select(bankPaymentsTable)
            ..where((p) =>
                p.beneficiaryId.equals(beneficiaryId) &
                p.isDeleted.equals(false))
            ..orderBy([
              (p) => OrderingTerm.desc(p.paymentDate),
              (p) => OrderingTerm.desc(p.createdAt),
            ])
            ..limit(1))
          .getSingleOrNull();

  Stream<List<BankPaymentsTableData>> watchBankPaymentsForContact(
          String contactId) =>
      (select(bankPaymentsTable)
            ..where((p) =>
                p.contactId.equals(contactId) & p.isDeleted.equals(false))
            ..orderBy([
              (p) => OrderingTerm.desc(p.paymentDate),
              (p) => OrderingTerm.desc(p.createdAt),
            ]))
          .watch();

  Future<void> softDeleteBankPayment(String id) =>
      (update(bankPaymentsTable)..where((p) => p.id.equals(id)))
          .write(BankPaymentsTableCompanion(
        isDeleted: const Value(true),
        syncedAt: const Value(null),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ));
}

// ── CONNECTION FACTORY ───────────────────────────────────────────────

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'agriledger.sqlite'));
    return SqfliteQueryExecutor.inDatabaseFolder(path: file.path);
  });
}
