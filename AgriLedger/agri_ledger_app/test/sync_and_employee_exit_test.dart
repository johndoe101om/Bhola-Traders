import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agri_ledger_app/core/sync/sync_engine.dart';
import 'package:agri_ledger_app/core/sync/sync_providers.dart';
import 'package:agri_ledger_app/core/theme/app_theme.dart';
import 'package:agri_ledger_app/data/local/local_database.dart';
import 'package:agri_ledger_app/data/models/employee_models.dart';
import 'package:agri_ledger_app/data/remote/supabase_sync_service.dart';
import 'package:agri_ledger_app/data/repositories/app_repository.dart';
import 'package:agri_ledger_app/data/repositories/providers.dart';
import 'package:agri_ledger_app/features/employees/screens/employee_detail_screen.dart';
import 'package:agri_ledger_app/features/employees/screens/employees_screen.dart';
import 'package:agri_ledger_app/features/home/widgets/sync_banner.dart';

class _NoOpTransactionExecutor extends _NoOpQueryExecutor
    implements TransactionExecutor {
  @override
  bool get supportsNestedTransactions => false;

  @override
  Future<void> send() async {}

  @override
  Future<void> rollback() async {}
}

class _NoOpQueryExecutor extends QueryExecutor {
  @override
  SqlDialect get dialect => SqlDialect.sqlite;

  @override
  Future<bool> ensureOpen(QueryExecutorUser user) async => true;

  @override
  Future<void> runBatched(BatchedStatements statements) async {}

  @override
  Future<int> runInsert(String statement, List<Object?> args) async => 1;

  @override
  Future<int> runUpdate(String statement, List<Object?> args) async => 1;

  @override
  Future<int> runDelete(String statement, List<Object?> args) async => 1;

  @override
  Future<void> runCustom(String statement, [List<Object?>? args]) async {}

  @override
  Future<List<Map<String, Object?>>> runSelect(
    String statement,
    List<Object?> args,
  ) async =>
      const [];

  @override
  TransactionExecutor beginTransaction() => _NoOpTransactionExecutor();

  @override
  QueryExecutor beginExclusive() => this;

  @override
  Future<void> close() async {}
}

class _FakeLocalDatabase extends LocalDatabase {
  _FakeLocalDatabase(super.executor);

  final Map<String, EmployeesTableData> employees = {};
  final Map<String, AttendancesTableData> attendances = {};
  final Map<String, PartiesTableData> parties = {};
  final Map<String, BeneficiariesTableData> beneficiaries = {};
  final Map<String, ContactsTableData> contacts = {};
  final List<SyncQueueTableData> syncQueue = [];
  int _nextQueueId = 1;

  final _pendingController = StreamController<int>.broadcast();

  void _notifyPending() {
    if (!_pendingController.isClosed) {
      _pendingController.add(syncQueue.length);
    }
  }

  @override
  Future<void> markEmployeeLeft(
    String id, {
    required String leftDate,
    String? leaveReason,
  }) async {
    final existing = employees[id];
    if (existing == null) return;
    employees[id] = EmployeesTableData(
      id: existing.id,
      name: existing.name,
      phone: existing.phone,
      email: existing.email,
      dailyWageRate: existing.dailyWageRate,
      aadhaarNumber: existing.aadhaarNumber,
      address: existing.address,
      joiningDate: existing.joiningDate,
      employeeType: existing.employeeType,
      teamGroup: existing.teamGroup,
      isActive: false,
      leftDate: leftDate,
      leaveReason: leaveReason,
      isDeleted: false,
      emergencyContact: existing.emergencyContact,
      notes: existing.notes,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
      syncedAt: null,
    );
  }

  @override
  Future<void> rejoinEmployee(
    String id, {
    double? dailyWageRate,
    String? notes,
  }) async {
    final existing = employees[id];
    if (existing == null) return;
    employees[id] = EmployeesTableData(
      id: existing.id,
      name: existing.name,
      phone: existing.phone,
      email: existing.email,
      dailyWageRate: dailyWageRate ?? existing.dailyWageRate,
      aadhaarNumber: existing.aadhaarNumber,
      address: existing.address,
      joiningDate: existing.joiningDate,
      employeeType: existing.employeeType,
      teamGroup: existing.teamGroup,
      isActive: true,
      leftDate: null,
      leaveReason: null,
      isDeleted: false,
      emergencyContact: existing.emergencyContact,
      notes: notes ?? existing.notes,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
      syncedAt: null,
    );
  }

  @override
  Future<EmployeesTableData?> getEmployeeById(String id) async => employees[id];

  @override
  Future<PartiesTableData?> getPartyById(String id) async => parties[id];

  @override
  Future<BeneficiariesTableData?> getBeneficiaryById(String id) async =>
      beneficiaries[id];

  @override
  Future<ContactsTableData?> getContactById(String id) async => contacts[id];

  @override
  Future<AttendancesTableData?> getAttendanceByEmployeeAndDate(
    String employeeId,
    String attendanceDate,
  ) async {
    for (final a in attendances.values) {
      if (a.employeeId == employeeId && a.attendanceDate == attendanceDate) {
        return a;
      }
    }
    return null;
  }

  @override
  Future<void> upsertEmployee(EmployeesTableCompanion data) async {
    final id = data.id.value;
    final prev = employees[id];
    employees[id] = EmployeesTableData(
      id: id,
      name: data.name.present ? data.name.value : (prev?.name ?? ''),
      phone: data.phone.present ? data.phone.value : prev?.phone,
      email: data.email.present ? data.email.value : prev?.email,
      dailyWageRate: data.dailyWageRate.present
          ? data.dailyWageRate.value
          : (prev?.dailyWageRate ?? 0),
      aadhaarNumber: data.aadhaarNumber.present
          ? data.aadhaarNumber.value
          : prev?.aadhaarNumber,
      address: data.address.present ? data.address.value : prev?.address,
      joiningDate: data.joiningDate.present
          ? data.joiningDate.value
          : (prev?.joiningDate ?? '2026-01-01'),
      employeeType: data.employeeType.present
          ? data.employeeType.value
          : (prev?.employeeType ?? 'labour'),
      teamGroup:
          data.teamGroup.present ? data.teamGroup.value : prev?.teamGroup,
      isActive: data.isActive.present
          ? data.isActive.value
          : (prev?.isActive ?? true),
      leftDate: data.leftDate.present ? data.leftDate.value : prev?.leftDate,
      leaveReason:
          data.leaveReason.present ? data.leaveReason.value : prev?.leaveReason,
      isDeleted: data.isDeleted.present
          ? data.isDeleted.value
          : (prev?.isDeleted ?? false),
      emergencyContact: data.emergencyContact.present
          ? data.emergencyContact.value
          : prev?.emergencyContact,
      notes: data.notes.present ? data.notes.value : prev?.notes,
      createdAt: data.createdAt.present
          ? data.createdAt.value
          : (prev?.createdAt ?? '2026-01-01T00:00:00Z'),
      updatedAt: data.updatedAt.present
          ? data.updatedAt.value
          : (prev?.updatedAt ?? '2026-01-01T00:00:00Z'),
      syncedAt: data.syncedAt.present ? data.syncedAt.value : prev?.syncedAt,
    );
  }

  @override
  Future<int> updateEmployeeById(
    String id,
    EmployeesTableCompanion employee,
  ) async {
    final prev = employees[id];
    if (prev == null) return 0;
    employees[id] = EmployeesTableData(
      id: prev.id,
      name: employee.name.present ? employee.name.value : prev.name,
      phone: employee.phone.present ? employee.phone.value : prev.phone,
      email: employee.email.present ? employee.email.value : prev.email,
      dailyWageRate: employee.dailyWageRate.present
          ? employee.dailyWageRate.value
          : prev.dailyWageRate,
      aadhaarNumber: employee.aadhaarNumber.present
          ? employee.aadhaarNumber.value
          : prev.aadhaarNumber,
      address: employee.address.present ? employee.address.value : prev.address,
      joiningDate: employee.joiningDate.present
          ? employee.joiningDate.value
          : prev.joiningDate,
      employeeType: employee.employeeType.present
          ? employee.employeeType.value
          : prev.employeeType,
      teamGroup: employee.teamGroup.present
          ? employee.teamGroup.value
          : prev.teamGroup,
      isActive:
          employee.isActive.present ? employee.isActive.value : prev.isActive,
      leftDate:
          employee.leftDate.present ? employee.leftDate.value : prev.leftDate,
      leaveReason: employee.leaveReason.present
          ? employee.leaveReason.value
          : prev.leaveReason,
      isDeleted: employee.isDeleted.present
          ? employee.isDeleted.value
          : prev.isDeleted,
      emergencyContact: employee.emergencyContact.present
          ? employee.emergencyContact.value
          : prev.emergencyContact,
      notes: employee.notes.present ? employee.notes.value : prev.notes,
      createdAt: employee.createdAt.present
          ? employee.createdAt.value
          : prev.createdAt,
      updatedAt: employee.updatedAt.present
          ? employee.updatedAt.value
          : prev.updatedAt,
      syncedAt:
          employee.syncedAt.present ? employee.syncedAt.value : prev.syncedAt,
    );
    return 1;
  }

  @override
  Future<int> updatePartyById(String id, PartiesTableCompanion data) async => 1;

  @override
  Future<int> updateTransactionById(
          String id, TransactionsTableCompanion data) async =>
      1;

  @override
  Future<int> updateAttendanceById(
          String id, AttendancesTableCompanion data) async =>
      1;

  @override
  Future<int> updateEmployeePaymentById(
          String id, EmployeePaymentsTableCompanion data) async =>
      1;

  @override
  Future<int> updateBeneficiaryById(
          String id, BeneficiariesTableCompanion data) async =>
      1;

  @override
  Future<int> updateContactById(String id, ContactsTableCompanion data) async =>
      1;

  @override
  Future<int> updateBankPaymentById(
          String id, BankPaymentsTableCompanion data) async =>
      1;

  @override
  Future<void> upsertAttendance(AttendancesTableCompanion data) async {
    final id = data.id.value;
    final prev = attendances[id];
    attendances[id] = AttendancesTableData(
      id: id,
      employeeId: data.employeeId.present
          ? data.employeeId.value
          : (prev?.employeeId ?? ''),
      attendanceDate: data.attendanceDate.present
          ? data.attendanceDate.value
          : (prev?.attendanceDate ?? ''),
      status:
          data.status.present ? data.status.value : (prev?.status ?? 'present'),
      checkInTime:
          data.checkInTime.present ? data.checkInTime.value : prev?.checkInTime,
      checkOutTime: data.checkOutTime.present
          ? data.checkOutTime.value
          : prev?.checkOutTime,
      absenceReason: data.absenceReason.present
          ? data.absenceReason.value
          : prev?.absenceReason,
      voiceRaw: data.voiceRaw.present ? data.voiceRaw.value : prev?.voiceRaw,
      overtimeHours: data.overtimeHours.present
          ? data.overtimeHours.value
          : prev?.overtimeHours,
      notificationSent: data.notificationSent.present
          ? data.notificationSent.value
          : (prev?.notificationSent ?? false),
      notes: data.notes.present ? data.notes.value : prev?.notes,
      createdAt: data.createdAt.present
          ? data.createdAt.value
          : (prev?.createdAt ?? '2026-01-01T00:00:00Z'),
      updatedAt: data.updatedAt.present
          ? data.updatedAt.value
          : (prev?.updatedAt ?? '2026-01-01T00:00:00Z'),
      syncedAt: data.syncedAt.present ? data.syncedAt.value : prev?.syncedAt,
    );
  }

  @override
  Future<List<SyncQueueTableData>> getAllPendingSyncItems() async =>
      List<SyncQueueTableData>.from(syncQueue);

  @override
  Future<int> getPendingSyncCount() async => syncQueue.length;

  @override
  Stream<int> watchPendingSyncCount() => _pendingController.stream;

  @override
  Future<int> addToSyncQueue({
    required String entityType,
    required String entityId,
    required String operation,
    required String payload,
  }) async {
    final id = _nextQueueId++;
    syncQueue.add(
      SyncQueueTableData(
        id: id,
        entityType: entityType,
        entityId: entityId,
        operation: operation,
        payload: payload,
        retryCount: 0,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
    _notifyPending();
    return id;
  }

  @override
  Future<void> removeSyncItem(int id) async {
    syncQueue.removeWhere((item) => item.id == id);
    _notifyPending();
  }

  @override
  Future<void> incrementSyncRetry(int id) async {
    final index = syncQueue.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final old = syncQueue[index];
    syncQueue[index] = SyncQueueTableData(
      id: old.id,
      entityType: old.entityType,
      entityId: old.entityId,
      operation: old.operation,
      payload: old.payload,
      retryCount: old.retryCount + 1,
      createdAt: old.createdAt,
    );
  }
}

class _FakeSupabaseSyncService extends SupabaseSyncService {
  _FakeSupabaseSyncService() : super(null);

  final List<List<SyncQueueTableData>> processedBatches = [];
  final List<String> pushedParentEmployees = [];
  bool pushEmployeeOnlineResult = true;

  Future<SyncQueueProcessResult> Function(List<SyncQueueTableData> items)?
      onProcessQueue;
  Future<PullChangesResult> Function(String? lastSyncTimestamp)? onPullChanges;

  @override
  Future<SyncQueueProcessResult> processSyncQueueDetailed(
    List<SyncQueueTableData> items,
  ) async {
    processedBatches.add(items);
    if (onProcessQueue != null) {
      return onProcessQueue!(items);
    }
    return SyncQueueProcessResult(
      acceptedQueueIds: items.map((e) => e.id).toSet(),
      acceptedEntityIds: items.map((e) => e.entityId).toSet(),
    );
  }

  @override
  Future<PullChangesResult> pullChangesDetailed(
      String? lastSyncTimestamp) async {
    if (onPullChanges != null) {
      return onPullChanges!(lastSyncTimestamp);
    }
    return const PullChangesResult(data: {});
  }

  @override
  Future<bool> pushEmployee(Map<String, dynamic> data) async {
    pushedParentEmployees.add(data['id'].toString());
    return pushEmployeeOnlineResult;
  }
}

class _WidgetRepoStub extends AppRepository {
  _WidgetRepoStub({
    this.activeEmployees = const [],
    this.leftEmployees = const [],
    this.pendingCount = 0,
    SyncResult? syncResult,
  })  : syncResult =
            syncResult ?? SyncResult(success: true, pushed: 0, pulled: 0),
        super(
          local: _FakeLocalDatabase(_NoOpQueryExecutor()),
          supabaseSync: _FakeSupabaseSyncService(),
        );

  final List<EmployeesTableData> activeEmployees;
  final List<EmployeesTableData> leftEmployees;
  int pendingCount;
  SyncResult syncResult;

  String? markedLeftEmployeeId;
  DateTime? markedLeftDate;
  String? markedLeftReason;

  String? rejoinedEmployeeId;
  double? rejoinedWageRate;
  String? rejoinedNotes;

  @override
  Stream<int> watchPendingSyncCount() => Stream.value(pendingCount);

  @override
  Future<SyncResult> syncNow({bool force = false}) async => syncResult;

  @override
  Future<Map<String, dynamic>> getEmployeeLedger(
    String employeeId, {
    DateTime? from,
    DateTime? to,
  }) async {
    return {
      'balance': 0.0,
      'gross_earned': 0.0,
      'total_paid': 0.0,
      'total_advances': 0.0,
    };
  }

  @override
  Future<void> markEmployeeLeft(
    String id, {
    required DateTime leftDate,
    String? leaveReason,
  }) async {
    markedLeftEmployeeId = id;
    markedLeftDate = leftDate;
    markedLeftReason = leaveReason;
  }

  @override
  Future<void> rejoinEmployee(
    String id, {
    double? dailyWageRate,
    String? notes,
  }) async {
    rejoinedEmployeeId = id;
    rejoinedWageRate = dailyWageRate;
    rejoinedNotes = notes;
  }
}

EmployeesTableData _makeEmployee({
  String id = 'emp-1',
  String name = 'Ramesh Kumar',
  bool isActive = true,
  String? leftDate,
  String? leaveReason,
  double dailyWageRate = 450,
  String updatedAt = '2026-12-01T06:00:00.000Z',
}) {
  return EmployeesTableData(
    id: id,
    name: name,
    phone: '9876543210',
    dailyWageRate: dailyWageRate,
    joiningDate: '2026-01-01',
    employeeType: 'labour',
    isActive: isActive,
    leftDate: leftDate,
    leaveReason: leaveReason,
    isDeleted: false,
    createdAt: '2026-01-01T00:00:00.000Z',
    updatedAt: updatedAt,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

    const connectivityChannel =
        MethodChannel('dev.fluttercommunity.plus/connectivity');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, (call) async {
      if (call.method == 'check') {
        return ['wifi'];
      }
      return null;
    });

    const connectivityStatusChannel =
        MethodChannel('dev.fluttercommunity.plus/connectivity_status');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            connectivityStatusChannel, (call) async => null);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SupabaseSyncService unconfigured guardrails', () {
    test('unconfigured client returns explicit failure instead of fake success',
        () async {
      final service = SupabaseSyncService(null);
      final items = [
        const SyncQueueTableData(
          id: 101,
          entityType: 'party',
          entityId: 'p-1',
          operation: 'create',
          payload: '{"id":"p-1","name":"Test"}',
          retryCount: 0,
          createdAt: '2026-12-15T00:00:00Z',
        ),
      ];

      final pushResult = await service.processSyncQueueDetailed(items);
      expect(pushResult.acceptedQueueIds, isEmpty);
      expect(pushResult.failedErrors.keys, contains(101));
      expect(pushResult.firstError, isNotNull);

      final pullResult = await service.pullChangesDetailed(null);
      expect(pullResult.hasCriticalErrors, isTrue);
      expect(pullResult.tableErrors, isNotEmpty);
    });
  });

  group('AppRepository exit/rejoin & sync orchestration', () {
    test(
        'markEmployeeLeft & rejoinEmployee update local DB and queue sync payloads when push fails',
        () async {
      final local = _FakeLocalDatabase(_NoOpQueryExecutor());
      final remote = _FakeSupabaseSyncService()
        ..pushEmployeeOnlineResult = false;
      local.employees['emp-1'] = _makeEmployee();
      final repo = AppRepository(local: local, supabaseSync: remote);

      await repo.markEmployeeLeft(
        'emp-1',
        leftDate: DateTime(2026, 12, 10),
        leaveReason: 'गाँव गए / Went Home',
      );

      final leftEmp = local.employees['emp-1']!;
      expect(leftEmp.isActive, isFalse);
      expect(leftEmp.leftDate, equals('2026-12-10'));
      expect(leftEmp.leaveReason, equals('गाँव गए / Went Home'));
      expect(local.syncQueue.length, equals(1));
      expect(local.syncQueue.single.entityType, equals('employee'));
      expect(
          local.syncQueue.single.payload, contains('"left_date":"2026-12-10"'));
      expect(local.syncQueue.single.payload, contains('"is_active":false'));

      await repo.rejoinEmployee(
        'emp-1',
        dailyWageRate: 525,
        notes: 'Rejoined for season',
      );

      final activeEmp = local.employees['emp-1']!;
      expect(activeEmp.isActive, isTrue);
      expect(activeEmp.leftDate, isNull);
      expect(activeEmp.leaveReason, isNull);
      expect(activeEmp.dailyWageRate, equals(525));
      expect(activeEmp.notes, equals('Rejoined for season'));
      expect(local.syncQueue.length, equals(2));
      expect(local.syncQueue.last.payload, contains('"is_active":true'));
    });

    test(
        'syncNow orders parents before children, returns false on partial failure, and retries FK failures after pushing parents',
        () async {
      final local = _FakeLocalDatabase(_NoOpQueryExecutor());
      final remote = _FakeSupabaseSyncService();
      local.employees['emp-1'] = _makeEmployee(id: 'emp-1');

      // Queue children before parent intentionally
      await local.addToSyncQueue(
        entityType: 'attendance',
        entityId: 'att-1',
        operation: 'create',
        payload:
            '{"id":"att-1","employee_id":"emp-1","attendance_date":"2026-12-15","status":"present"}',
      );
      await local.addToSyncQueue(
        entityType: 'bank_payment',
        entityId: 'bp-1',
        operation: 'create',
        payload: '{"id":"bp-1","beneficiary_id":"ben-1","amount":1000}',
      );
      await local.addToSyncQueue(
        entityType: 'employee',
        entityId: 'emp-1',
        operation: 'update',
        payload: '{"id":"emp-1","name":"Ramesh Kumar"}',
      );

      var callCount = 0;
      remote.onProcessQueue = (items) async {
        callCount++;
        if (callCount == 1) {
          // Parents must precede children in the sorted batch
          expect(items.first.entityType, equals('employee'));
          final empItem = items.firstWhere((e) => e.entityType == 'employee');
          final attItem = items.firstWhere((e) => e.entityType == 'attendance');
          final bpItem =
              items.firstWhere((e) => e.entityType == 'bank_payment');
          return SyncQueueProcessResult(
            acceptedQueueIds: {empItem.id},
            acceptedEntityIds: {empItem.entityId},
            fkFailedQueueIds: {attItem.id},
            failedErrors: {
              attItem.id: '23503: foreign key violation',
              bpItem.id: 'Table bank_payments missing — run migration SQL',
            },
            firstError: 'Table bank_payments missing — run migration SQL',
          );
        }
        // FK retry for attendance succeeds once parent employee was pushed
        return SyncQueueProcessResult(
          acceptedQueueIds: items.map((e) => e.id).toSet(),
          acceptedEntityIds: items.map((e) => e.entityId).toSet(),
        );
      };

      final repo = AppRepository(local: local, supabaseSync: remote);
      final result = await repo.syncNow();

      expect(result.success, isFalse);
      expect(result.pushed, equals(2));
      expect(remote.pushedParentEmployees, contains('emp-1'));
      expect(local.syncQueue.length, equals(1));
      expect(local.syncQueue.single.entityType, equals('bank_payment'));
      expect(local.syncQueue.single.retryCount, equals(1));
      expect(result.message, contains('bank_payments'));
    });

    test(
        'syncNow pulls left employee comparing UTC instants against naive local timestamps and advances sync timestamp',
        () async {
      final local = _FakeLocalDatabase(_NoOpQueryExecutor());
      final remote = _FakeSupabaseSyncService();

      local.employees['emp-tz'] = _makeEmployee(
        id: 'emp-tz',
        isActive: true,
        updatedAt: '2026-12-15T06:00:00.000',
      );

      remote.onPullChanges = (_) async => const PullChangesResult(
            data: {
              'employees': [
                {
                  'id': 'emp-tz',
                  'name': 'Ramesh Kumar',
                  'dailyWageRate': 450,
                  'joiningDate': '2026-01-01',
                  'employeeType': 'labour',
                  'isActive': false,
                  'leftDate': '2026-12-14',
                  'leaveReason': 'Left for harvest',
                  'isDeleted': false,
                  'createdAt': '2026-01-01T00:00:00+00:00',
                  'updatedAt': '2026-12-15T18:00:00+00:00',
                },
              ],
            },
            maxServerUpdatedAt: '2026-12-15T18:00:00.000Z',
          );

      final repo = AppRepository(local: local, supabaseSync: remote);
      final res = await repo.syncNow();

      expect(res.success, isTrue);
      expect(res.pulled, equals(1));
      final updated = local.employees['emp-tz']!;
      expect(updated.isActive, isFalse);
      expect(updated.leftDate, equals('2026-12-14'));
      expect(updated.leaveReason, equals('Left for harvest'));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('last_sync_timestamp'),
          equals('2026-12-15T17:59:55.000Z'));
    });

    test(
        'syncNow does NOT advance last_sync_timestamp when pull has critical table errors',
        () async {
      SharedPreferences.setMockInitialValues({
        'last_sync_timestamp': '2026-12-10T00:00:00.000Z',
      });
      final local = _FakeLocalDatabase(_NoOpQueryExecutor());
      final remote = _FakeSupabaseSyncService();

      remote.onPullChanges = (_) async => const PullChangesResult(
            data: {},
            tableErrors: {'parties': 'Network timeout'},
          );

      final repo = AppRepository(local: local, supabaseSync: remote);
      final res = await repo.syncNow();

      expect(res.success, isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('last_sync_timestamp'),
          equals('2026-12-10T00:00:00.000Z'));
    });
  });

  group('SyncEngine & SyncBanner UI', () {
    test(
        'SyncEngine enters failed state on unsuccessful sync and clears lastError on recovery',
        () async {
      final repo = _WidgetRepoStub(
        pendingCount: 2,
        syncResult: SyncResult(
          success: false,
          pushed: 0,
          pulled: 0,
          message: 'Table bank_payments missing',
        ),
      );

      final engine = SyncEngine(repo: repo);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final failedRes = await engine.syncNow(force: true);
      expect(failedRes.success, isFalse);
      expect(engine.state.status, equals(SyncStatus.failed));
      expect(engine.state.lastError, contains('Table bank_payments missing'));

      repo.pendingCount = 0;
      repo.syncResult = SyncResult(success: true, pushed: 2, pulled: 1);
      final okRes = await engine.syncNow(force: true);
      expect(okRes.success, isTrue);
      expect(engine.state.status, equals(SyncStatus.success));
      expect(engine.state.lastError, isNull);
      expect(engine.state.pushedCount, equals(2));
      expect(engine.state.pulledCount, equals(1));

      engine.dispose();
    });

    testWidgets(
        'SyncBanner displays pending count and shows error snackbar instead of 0 entries synced',
        (tester) async {
      final repo = _WidgetRepoStub(
        pendingCount: 2,
        syncResult: SyncResult(
          success: false,
          pushed: 0,
          pulled: 0,
          message: 'Table bank_payments missing',
        ),
      );
      final engine = SyncEngine(repo: repo);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRepositoryProvider.overrideWithValue(repo),
            syncCountProvider.overrideWith((ref) => Stream.value(2)),
            syncEngineProvider.overrideWith((ref) => engine),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: Column(
                children: [SyncBanner()],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.textContaining('2 pending'), findsOneWidget);
      expect(find.text('Sync Now'), findsOneWidget);

      await tester.tap(find.text('Sync Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('0 entries synced!'), findsNothing);
      expect(find.textContaining('Table bank_payments missing'), findsWidgets);

      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('Labour Left / Rejoin Screens & Dialogs', () {
    testWidgets(
        'EmployeesScreen renders Left tab and separates active vs left workers',
        (tester) async {
      final activeEmp = _makeEmployee(id: 'emp-a', name: 'Active Mohan');
      final leftEmp = _makeEmployee(
        id: 'emp-l',
        name: 'Left Sohan',
        isActive: false,
        leftDate: '2026-12-05',
        leaveReason: 'Moved home',
      );
      final repo = _WidgetRepoStub(
        activeEmployees: [activeEmp],
        leftEmployees: [leftEmp],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRepositoryProvider.overrideWithValue(repo),
            employeesStreamProvider
                .overrideWith((ref, type) => Stream.value([activeEmp])),
            leftEmployeesStreamProvider
                .overrideWith((ref) => Stream.value([leftEmp])),
            todayWorkforceStatsProvider.overrideWith(
              (ref) async => const WorkforceSummary(
                totalEmployees: 1,
                presentCount: 1,
                halfDayCount: 0,
                absentCount: 0,
                notMarkedCount: 0,
                totalWagesToday: 450,
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const EmployeesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Active Mohan'), findsOneWidget);
      expect(find.textContaining('Left Sohan'), findsNothing);

      final leftTab = find.text('काम छोड़े\nLeft');
      expect(leftTab, findsOneWidget);
      await tester.tap(leftTab);
      await tester.pumpAndSettle();

      expect(find.textContaining('Left Sohan'), findsOneWidget);
      expect(find.textContaining('Active Mohan'), findsNothing);
    });

    testWidgets(
        'EmployeeDetailScreen shows left banner and calls rejoinEmployee when Rejoin dialog confirmed',
        (tester) async {
      final leftEmp = _makeEmployee(
        id: 'emp-l',
        name: 'Left Sohan',
        isActive: false,
        leftDate: '2026-12-05',
        leaveReason: 'गाँव गया',
      );
      final repo = _WidgetRepoStub(leftEmployees: [leftEmp]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRepositoryProvider.overrideWithValue(repo),
            employeeByIdStreamProvider('emp-l')
                .overrideWith((ref) => Stream.value(leftEmp)),
            employeeAttendanceStreamProvider('emp-l')
                .overrideWith((ref) => Stream.value(const [])),
            employeePaymentsStreamProvider('emp-l')
                .overrideWith((ref) => Stream.value(const [])),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const EmployeeDetailScreen(employeeId: 'emp-l'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('काम छोड़ दिया / Left Job'), findsOneWidget);
      expect(find.textContaining('गाँव गया'), findsOneWidget);

      await tester.tap(find.text('वापस जोड़ें'));
      await tester.pumpAndSettle();

      expect(find.text('वापस काम पर जोड़ें / Rejoin'), findsOneWidget);
      await tester.tap(find.text('वापस जोड़ें / Rejoin'));
      await tester.pumpAndSettle();

      expect(repo.rejoinedEmployeeId, equals('emp-l'));
    });

    testWidgets(
        'EmployeeDetailScreen calls markEmployeeLeft when Mark Left dialog confirmed',
        (tester) async {
      final activeEmp = _makeEmployee(id: 'emp-a', name: 'Active Mohan');
      final repo = _WidgetRepoStub(activeEmployees: [activeEmp]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRepositoryProvider.overrideWithValue(repo),
            employeeByIdStreamProvider('emp-a')
                .overrideWith((ref) => Stream.value(activeEmp)),
            employeeAttendanceStreamProvider('emp-a')
                .overrideWith((ref) => Stream.value(const [])),
            employeePaymentsStreamProvider('emp-a')
                .overrideWith((ref) => Stream.value(const [])),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const EmployeeDetailScreen(employeeId: 'emp-a'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('काम छोड़ा'));
      await tester.pumpAndSettle();

      expect(find.text('काम छोड़ा / Left Job'), findsOneWidget);
      await tester.tap(find.text('गाँव गए / Went Home'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('चिह्नित करें / Mark Left'));
      await tester.pumpAndSettle();

      expect(repo.markedLeftEmployeeId, equals('emp-a'));
      expect(repo.markedLeftReason, equals('गाँव गए / Went Home'));
    });
  });
}
