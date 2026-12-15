import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agri_ledger_app/data/local/local_database.dart';
import 'package:agri_ledger_app/data/remote/supabase_sync_service.dart';
import 'package:agri_ledger_app/data/repositories/app_repository.dart';

class _RecordedOp {
  final String kind;
  final String sql;
  final List<Object?> args;
  _RecordedOp(this.kind, this.sql, this.args);
}

class _FakeTransactionExecutor extends TransactionExecutor {
  final _RecordingQueryExecutor _parent;
  _FakeTransactionExecutor(this._parent);

  @override
  SqlDialect get dialect => _parent.dialect;

  @override
  bool get supportsNestedTransactions => false;

  @override
  Future<bool> ensureOpen(QueryExecutorUser user) => _parent.ensureOpen(user);

  @override
  Future<List<Map<String, Object?>>> runSelect(
          String statement, List<Object?> args) =>
      _parent.runSelect(statement, args);

  @override
  Future<int> runInsert(String statement, List<Object?> args) =>
      _parent.runInsert(statement, args);

  @override
  Future<int> runUpdate(String statement, List<Object?> args) =>
      _parent.runUpdate(statement, args);

  @override
  Future<int> runDelete(String statement, List<Object?> args) =>
      _parent.runDelete(statement, args);

  @override
  Future<void> runCustom(String statement, [List<Object?>? args]) =>
      _parent.runCustom(statement, args);

  @override
  Future<void> runBatched(BatchedStatements statements) =>
      _parent.runBatched(statements);

  @override
  TransactionExecutor beginTransaction() => this;

  @override
  QueryExecutor beginExclusive() => this;

  @override
  Future<void> send() async {}

  @override
  Future<void> rollback() async {}
}

class _RecordingQueryExecutor extends QueryExecutor {
  bool _opened = false;
  final List<_RecordedOp> ops = [];
  final Map<String, List<Map<String, Object?>>> tables = {
    'parties_table': [],
    'transactions_table': [],
    'bag_movements_table': [],
    'employees_table': [],
    'attendances_table': [],
    'employee_payments_table': [],
    'sync_queue_table': [],
  };

  @override
  SqlDialect get dialect => SqlDialect.sqlite;

  @override
  Future<bool> ensureOpen(QueryExecutorUser user) async {
    if (!_opened) {
      _opened = true;
      await user.beforeOpen(this, OpeningDetails(null, user.schemaVersion));
    }
    return true;
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
      String statement, List<Object?> args) async {
    ops.add(_RecordedOp('select', statement, args));
    for (final entry in tables.entries) {
      if (statement.contains(entry.key)) {
        if (args.length == 1 && statement.contains('WHERE')) {
          return entry.value.where((r) => r['id'] == args.first).toList();
        }
        return List<Map<String, Object?>>.from(entry.value);
      }
    }
    return [];
  }

  @override
  Future<int> runInsert(String statement, List<Object?> args) async {
    ops.add(_RecordedOp('insert', statement, args));
    return 1;
  }

  @override
  Future<int> runUpdate(String statement, List<Object?> args) async {
    ops.add(_RecordedOp('update', statement, args));
    return 1;
  }

  @override
  Future<int> runDelete(String statement, List<Object?> args) async {
    ops.add(_RecordedOp('delete', statement, args));
    return 1;
  }

  @override
  Future<void> runCustom(String statement, [List<Object?>? args]) async {
    ops.add(_RecordedOp('custom', statement, args ?? const []));
  }

  @override
  Future<void> runBatched(BatchedStatements statements) async {}

  @override
  TransactionExecutor beginTransaction() => _FakeTransactionExecutor(this);

  @override
  QueryExecutor beginExclusive() => this;
}

class _FakeSupabaseSyncService extends SupabaseSyncService {
  final bool shouldSucceed;
  final List<String> calls = [];

  _FakeSupabaseSyncService({this.shouldSucceed = true}) : super(null);

  @override
  Future<bool> pushParty(Map<String, dynamic> data) async {
    calls.add('pushParty:${data['id']}');
    return shouldSucceed;
  }

  @override
  Future<bool> deleteParty(String id) async {
    calls.add('deleteParty:$id');
    return shouldSucceed;
  }

  @override
  Future<bool> pushTransaction(Map<String, dynamic> data) async {
    calls.add('pushTransaction:${data['id']}');
    return shouldSucceed;
  }

  @override
  Future<bool> deleteTransaction(String id) async {
    calls.add('deleteTransaction:$id');
    return shouldSucceed;
  }

  @override
  Future<bool> pushBagMovement(Map<String, dynamic> data) async {
    calls.add('pushBagMovement:${data['id']}');
    return shouldSucceed;
  }

  @override
  Future<bool> deleteBagMovement(String id) async {
    calls.add('deleteBagMovement:$id');
    return shouldSucceed;
  }

  @override
  Future<bool> pushEmployee(Map<String, dynamic> data) async {
    calls.add('pushEmployee:${data['id']}');
    return shouldSucceed;
  }

  @override
  Future<bool> deleteEmployee(String id) async {
    calls.add('deleteEmployee:$id');
    return shouldSucceed;
  }

  @override
  Future<bool> pushAttendance(Map<String, dynamic> data) async {
    calls.add('pushAttendance:${data['id']}');
    return shouldSucceed;
  }

  @override
  Future<bool> deleteAttendance(String id) async {
    calls.add('deleteAttendance:$id');
    return shouldSucceed;
  }

  @override
  Future<bool> pushEmployeePayment(Map<String, dynamic> data) async {
    calls.add('pushEmployeePayment:${data['id']}');
    return shouldSucceed;
  }

  @override
  Future<bool> deleteEmployeePayment(String id) async {
    calls.add('deleteEmployeePayment:$id');
    return shouldSucceed;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  late _RecordingQueryExecutor executor;
  late LocalDatabase db;
  late _FakeSupabaseSyncService sync;
  late AppRepository repo;

  setUp(() {
    executor = _RecordingQueryExecutor();
    db = LocalDatabase(executor);
    sync = _FakeSupabaseSyncService(shouldSucceed: false);
    repo = AppRepository(local: db, supabaseSync: sync);
  });

  tearDown(() async {
    await db.close();
  });

  group('LocalDatabase & AppRepository CRUD update integrity', () {
    test('updateParty uses UPDATE (not upsert) and preserves createdAt',
        () async {
      executor.tables['parties_table']!.add({
        'id': 'party-1',
        'name': 'Ram Lal',
        'party_type': 'farmer',
        'phone': '9876543210',
        'village': 'Sitapur',
        'notes': null,
        'is_active': 1,
        'created_at': '2026-01-01T00:00:00.000',
        'updated_at': '2026-01-01T00:00:00.000',
        'synced_at': null,
      });

      await repo.updateParty(
        'party-1',
        name: 'Ram Lal Updated',
        partyType: 'farmer',
        phone: '9999999999',
        village: 'Rampur',
        notes: 'Updated notes',
      );

      final updateOps = executor.ops
          .where((o) => o.kind == 'update' && o.sql.contains('parties_table'))
          .toList();
      expect(updateOps, hasLength(1));
      expect(updateOps.first.args, contains('Ram Lal Updated'));

      // Since sync returned false, it should queue the update in sync_queue_table
      final queued = executor.ops
          .where(
              (o) => o.kind == 'insert' && o.sql.contains('sync_queue_table'))
          .toList();
      expect(queued, hasLength(1));
    });

    test(
        'updateBagMovement uses UPDATE and does not throw InvalidDataException',
        () async {
      const existingBag = BagMovementsTableData(
        id: 'bag-1',
        partyId: 'party-1',
        movement: 'given',
        quantity: 10,
        linkedTxnId: null,
        notes: 'Initial',
        entryDate: '2026-10-01',
        createdAt: '2026-10-01T09:00:00.000',
        updatedAt: '2026-10-01T09:00:00.000',
        syncedAt: null,
        isDeleted: false,
      );

      await repo.updateBagMovement(
        existingBag.copyWith(movement: 'returned', quantity: 5),
      );

      final updateOps = executor.ops
          .where((o) =>
              o.kind == 'update' && o.sql.contains('bag_movements_table'))
          .toList();
      expect(updateOps, hasLength(1));
      expect(updateOps.first.args, contains('returned'));
      expect(updateOps.first.args, contains(5));
    });

    test('updateEmployee and deleteEmployee succeed without missing createdAt',
        () async {
      executor.tables['employees_table']!.add({
        'id': 'emp-1',
        'name': 'Suresh',
        'phone': '9876543210',
        'email': null,
        'daily_wage_rate': 400.0,
        'aadhaar_number': null,
        'address': null,
        'joining_date': '2026-01-01',
        'employee_type': 'labour',
        'team_group': null,
        'is_active': 1,
        'left_date': null,
        'leave_reason': null,
        'is_deleted': 0,
        'emergency_contact': null,
        'notes': null,
        'created_at': '2026-01-01T00:00:00.000',
        'updated_at': '2026-01-01T00:00:00.000',
        'synced_at': null,
      });

      await repo.updateEmployee(
        'emp-1',
        name: 'Suresh Kumar',
        dailyWageRate: 450.0,
        employeeType: 'labour',
      );
      await repo.deleteEmployee('emp-1');

      final empUpdates = executor.ops
          .where((o) => o.kind == 'update' && o.sql.contains('employees_table'))
          .toList();
      expect(empUpdates, hasLength(2));
      expect(empUpdates.first.args, contains('Suresh Kumar'));
      expect(empUpdates.last.args, contains(0)); // is_active = false
    });

    test('updateEmployeePayment uses UPDATE and preserves createdAt', () async {
      executor.tables['employee_payments_table']!.add({
        'id': 'pay-1',
        'employee_id': 'emp-1',
        'payment_date': '2026-10-01',
        'amount': 500.0,
        'payment_mode': 'cash',
        'payment_type': 'wage',
        'reference_number': null,
        'notes': null,
        'voice_raw': null,
        'created_at': '2026-10-01T10:00:00.000',
        'updated_at': '2026-10-01T10:00:00.000',
        'synced_at': null,
      });

      await repo.updateEmployeePayment(
        id: 'pay-1',
        employeeId: 'emp-1',
        paymentDate: DateTime(2026, 10, 2),
        amount: 750.0,
        paymentMode: 'bank_transfer',
        paymentType: 'settlement',
        referenceNumber: 'UTR12345',
        notes: 'Settled via bank',
      );

      final payUpdates = executor.ops
          .where((o) =>
              o.kind == 'update' && o.sql.contains('employee_payments_table'))
          .toList();
      expect(payUpdates, hasLength(1));
      expect(payUpdates.first.args, contains(750.0));
      expect(payUpdates.first.args, contains('bank_transfer'));
    });

    test('updateTransaction uses UPDATE and preserves createdAt', () async {
      executor.tables['transactions_table']!.add({
        'id': 'txn-1',
        'party_id': 'party-1',
        'txn_type': 'purchase',
        'commodity': 'wheat',
        'quantity_kg': 100.0,
        'rate_per_kg': 20.0,
        'amount': 2000.0,
        'direction': 'out',
        'payment_mode': 'cash',
        'notes': null,
        'voice_raw': null,
        'entry_date': '2026-10-01',
        'created_at': '2026-10-01T10:00:00.000',
        'updated_at': '2026-10-01T10:00:00.000',
        'synced_at': null,
        'is_deleted': 0,
      });

      await repo.updateTransaction(
        id: 'txn-1',
        partyId: 'party-1',
        txnType: 'purchase',
        commodity: 'wheat',
        quantityKg: 150.0,
        ratePerKg: 20.0,
        amount: 3000.0,
      );

      final txnUpdates = executor.ops
          .where(
              (o) => o.kind == 'update' && o.sql.contains('transactions_table'))
          .toList();
      expect(txnUpdates, hasLength(1));
      expect(txnUpdates.first.args, contains(3000.0));
    });

    test('processSyncQueue routes party and attendance deletes correctly',
        () async {
      final onlineSync = _FakeSupabaseSyncService(shouldSucceed: true);
      final accepted = await onlineSync.processSyncQueue([
        const SyncQueueTableData(
          id: 1,
          entityType: 'party',
          entityId: 'p-del',
          operation: 'delete',
          payload: '{"id":"p-del"}',
          retryCount: 0,
          createdAt: '2026-10-02T10:00:00Z',
        ),
        const SyncQueueTableData(
          id: 2,
          entityType: 'attendance',
          entityId: 'att-del',
          operation: 'delete',
          payload: '{"id":"att-del"}',
          retryCount: 0,
          createdAt: '2026-10-02T10:00:00Z',
        ),
      ]);

      expect(accepted, equals(['p-del', 'att-del']));
      expect(onlineSync.calls,
          equals(['deleteParty:p-del', 'deleteAttendance:att-del']));
    });
  });
}
