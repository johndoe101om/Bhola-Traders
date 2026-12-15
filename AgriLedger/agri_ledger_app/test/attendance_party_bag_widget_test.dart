import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agri_ledger_app/core/theme/app_theme.dart';
import 'package:agri_ledger_app/data/local/local_database.dart';
import 'package:agri_ledger_app/data/remote/supabase_sync_service.dart';
import 'package:agri_ledger_app/data/repositories/app_repository.dart';
import 'package:agri_ledger_app/data/repositories/providers.dart';
import 'package:agri_ledger_app/features/bags/screens/bag_entry_screen.dart';
import 'package:agri_ledger_app/features/employees/screens/add_employee_screen.dart';
import 'package:agri_ledger_app/features/employees/screens/attendance_screen.dart';
import 'package:agri_ledger_app/features/employees/screens/employee_detail_screen.dart';
import 'package:agri_ledger_app/features/parties/screens/add_party_screen.dart';

class _StubAppRepository extends AppRepository {
  String? lastUpdatedPartyId;
  String? lastUpdatedPartyName;
  BagMovementsTableData? lastUpdatedBag;
  String? lastUpdatedEmployeeId;
  String? lastUpdatedEmployeeName;
  double? lastUpdatedPaymentAmount;
  String? lastUpdatedPaymentMode;
  List<Map<String, dynamic>>? lastBulkAttendanceItems;

  final List<PartiesTableData> parties;
  final List<EmployeesTableData> employees;

  _StubAppRepository({
    this.parties = const [],
    this.employees = const [],
  }) : super(
          local: LocalDatabase(),
          supabaseSync: SupabaseSyncService(null),
        );

  @override
  Future<PartiesTableData?> getPartyById(String id) async {
    return parties.where((p) => p.id == id).firstOrNull;
  }

  @override
  Future<List<PartiesTableData>> getParties(
      {String? type, String? search}) async {
    return parties;
  }

  @override
  Future<void> updateParty(
    String id, {
    required String name,
    required String partyType,
    String? phone,
    String? village,
    String? notes,
  }) async {
    lastUpdatedPartyId = id;
    lastUpdatedPartyName = name;
  }

  @override
  Future<void> updateBagMovement(BagMovementsTableData bag) async {
    lastUpdatedBag = bag;
  }

  @override
  Future<void> updateEmployee(
    String id, {
    required String name,
    required double dailyWageRate,
    String? phone,
    String? email,
    String? aadhaarNumber,
    String? address,
    DateTime? joiningDate,
    String employeeType = 'labour',
    String? teamGroup,
    bool isActive = true,
    DateTime? leftDate,
    String? leaveReason,
    String? emergencyContact,
    String? notes,
  }) async {
    lastUpdatedEmployeeId = id;
    lastUpdatedEmployeeName = name;
  }

  @override
  Future<void> updateEmployeePayment({
    required String id,
    required String employeeId,
    required DateTime paymentDate,
    required double amount,
    String paymentMode = 'cash',
    String paymentType = 'wage',
    String? referenceNumber,
    String? notes,
    String? voiceRaw,
  }) async {
    lastUpdatedPaymentAmount = amount;
    lastUpdatedPaymentMode = paymentMode;
  }

  @override
  Future<void> bulkMarkAttendance({
    required DateTime date,
    required List<Map<String, dynamic>> items,
  }) async {
    lastBulkAttendanceItems = items;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const emp1 = EmployeesTableData(
    id: 'emp-1',
    name: 'Ramesh',
    phone: '9876543210',
    dailyWageRate: 400.0,
    joiningDate: '2026-01-01',
    employeeType: 'labour',
    isActive: true,
    isDeleted: false,
    createdAt: '2026-01-01T00:00:00Z',
    updatedAt: '2026-01-01T00:00:00Z',
  );

  const emp2 = EmployeesTableData(
    id: 'emp-2',
    name: 'Suresh',
    phone: '9876543211',
    dailyWageRate: 500.0,
    joiningDate: '2026-01-01',
    employeeType: 'driver',
    isActive: true,
    isDeleted: false,
    createdAt: '2026-01-01T00:00:00Z',
    updatedAt: '2026-01-01T00:00:00Z',
  );

  const party1 = PartiesTableData(
    id: 'party-1',
    name: 'Ram Lal',
    partyType: 'farmer',
    phone: '9876543210',
    village: 'Sitapur',
    isActive: true,
    createdAt: '2026-01-01T00:00:00Z',
    updatedAt: '2026-01-01T00:00:00Z',
  );

  const bag1 = BagMovementsTableData(
    id: 'bag-1',
    partyId: 'party-1',
    movement: 'given',
    quantity: 12,
    entryDate: '2026-10-01',
    createdAt: '2026-10-01T00:00:00Z',
    updatedAt: '2026-10-01T00:00:00Z',
    isDeleted: false,
  );

  group('AttendanceScreen single & multi-person isolation', () {
    testWidgets(
        'All-staff mode keeps cards collapsed initially and expands only one person at a time',
        (tester) async {
      final repo = _StubAppRepository(employees: [emp1, emp2]);
      final targetDate = DateTime(2026, 10, 2);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRepositoryProvider.overrideWithValue(repo),
            employeesStreamProvider('')
                .overrideWith((ref) => Stream.value([emp1, emp2])),
            attendanceForDateStreamProvider(targetDate)
                .overrideWith((ref) => Stream.value(const [])),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: AttendanceScreen(initialDate: targetDate),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Both names appear, but neither is expanded or pre-marked present
      expect(find.text('Ramesh'), findsOneWidget);
      expect(find.text('Suresh'), findsOneWidget);
      expect(find.text('A • गैरहाजिर'), findsNothing);
      expect(find.text('चुनें / Tap'), findsNWidgets(2));

      // Tap Ramesh -> expands ONLY Ramesh (1 set of status buttons visible)
      await tester.tap(find.text('Ramesh'));
      await tester.pumpAndSettle();
      expect(find.text('A • गैरहाजिर'), findsOneWidget);

      // Mark Ramesh Present
      await tester.tap(find.text('P • उपस्थित'));
      await tester.pumpAndSettle();

      // Tap Suresh -> expands ONLY Suresh and collapses Ramesh
      await tester.tap(find.text('Suresh'));
      await tester.pumpAndSettle();
      expect(find.text('A • गैरहाजिर'), findsOneWidget);

      // Save -> only Ramesh was marked, so Suresh is NOT silently saved as Present
      await tester.tap(find.text('हाजिरी सेव करें / Save Marked Attendance'));
      await tester.pumpAndSettle();

      expect(repo.lastBulkAttendanceItems, hasLength(1));
      expect(
          repo.lastBulkAttendanceItems!.first['employeeId'], equals('emp-1'));
      expect(repo.lastBulkAttendanceItems!.first['status'], equals('present'));
    });

    testWidgets(
        'Single-staff mode with initialEmployeeId shows only that labour',
        (tester) async {
      final repo = _StubAppRepository(employees: [emp1, emp2]);
      final targetDate = DateTime(2026, 10, 2);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRepositoryProvider.overrideWithValue(repo),
            employeesStreamProvider('')
                .overrideWith((ref) => Stream.value([emp1, emp2])),
            attendanceForDateStreamProvider(targetDate)
                .overrideWith((ref) => Stream.value(const [])),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: AttendanceScreen(
              initialDate: targetDate,
              initialEmployeeId: emp1.id,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ramesh'), findsOneWidget);
      expect(find.text('Suresh'), findsNothing);
      expect(find.text('P • उपस्थित'), findsOneWidget);
      expect(find.text('सभी दिखाएं / Show All'), findsOneWidget);
    });

    testWidgets(
        'Overtime dropdown handles 1.5h pre-existing value and updates wages on change',
        (tester) async {
      final repo = _StubAppRepository(employees: [emp1]);
      final targetDate = DateTime(2026, 10, 2);
      const existingAtt = AttendancesTableData(
        id: 'att-1',
        employeeId: 'emp-1',
        attendanceDate: '2026-10-02',
        status: 'overtime',
        overtimeHours: 1.5,
        notificationSent: false,
        createdAt: '2026-10-02T00:00:00Z',
        updatedAt: '2026-10-02T00:00:00Z',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRepositoryProvider.overrideWithValue(repo),
            employeeByIdStreamProvider('emp-1')
                .overrideWith((ref) => Stream.value(emp1)),
            employeesStreamProvider('')
                .overrideWith((ref) => Stream.value([emp1])),
            attendanceForDateStreamProvider(targetDate)
                .overrideWith((ref) => Stream.value([existingAtt])),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: AttendanceScreen(
              initialDate: targetDate,
              initialEmployeeId: emp1.id,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('1.5 घंटे / hrs'), findsOneWidget);

      await tester.tap(find.byType(DropdownButton<double>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('4 घंटे / hrs').last);
      await tester.pumpAndSettle();

      // Daily rate 400 -> OT rate = (400/8)*1.5 = 75/hr -> 4h OT = 300 -> Total 700
      expect(find.textContaining('700'), findsWidgets);
    });
  });

  group('Party, Bag, and Employee Edit Screens', () {
    testWidgets('AddPartyScreen edits party name and calls updateParty',
        (tester) async {
      final repo = _StubAppRepository(parties: [party1]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const AddPartyScreen(party: party1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Ram Lal Ji');
      final saveBtn = find.text('सेव करें / Save');
      await tester.scrollUntilVisible(
        saveBtn,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.lastUpdatedPartyId, equals('party-1'));
      expect(repo.lastUpdatedPartyName, equals('Ram Lal Ji'));
    });

    testWidgets(
        'BagEntryScreen edits bag entry cleanly on compact screen without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final repo = _StubAppRepository(parties: [party1]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const BagEntryScreen(partyId: 'party-1', bag: bag1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Ram Lal'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '25');
      final updateBtn = find.text('अपडेट करें / Update');
      await tester.ensureVisible(updateBtn);
      await tester.pumpAndSettle();
      await tester.tap(updateBtn);
      await tester.pumpAndSettle();

      expect(repo.lastUpdatedBag, isNotNull);
      expect(repo.lastUpdatedBag!.quantity, equals(25));
    });

    testWidgets(
        'AddEmployeeScreen validates Aadhaar max length and updates employee',
        (tester) async {
      final repo = _StubAppRepository(employees: [emp1]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const AddEmployeeScreen(employeeTableData: emp1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll to Aadhaar field inside the lazy ListView and enter >12 digits
      final aadhaarField =
          find.widgetWithText(TextFormField, 'आधार नं. / Aadhaar No.');
      await tester.scrollUntilVisible(
        aadhaarField,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(aadhaarField);
      await tester.enterText(aadhaarField, '1234567890123');
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();
      final aadhaarErr = find.text('अधिकतम 12 अंक / Max 12 digits');
      await tester.scrollUntilVisible(
        aadhaarErr,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(aadhaarErr, findsOneWidget);
      expect(repo.lastUpdatedEmployeeId, isNull);

      // Fix Aadhaar and scroll back up to update name
      await tester.enterText(aadhaarField, '123456789012');
      final nameField = find.widgetWithText(TextFormField, 'नाम / Full Name *');
      await tester.scrollUntilVisible(
        nameField,
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(nameField);
      await tester.enterText(nameField, 'Ramesh Bhai');
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();

      expect(repo.lastUpdatedEmployeeId, equals('emp-1'));
      expect(repo.lastUpdatedEmployeeName, equals('Ramesh Bhai'));
    });

    testWidgets('EmployeeDetailScreen shows not-found when employee is missing',
        (tester) async {
      final repo = _StubAppRepository(employees: [emp1]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRepositoryProvider.overrideWithValue(repo),
            employeeByIdStreamProvider('missing-id')
                .overrideWith((ref) => Stream.value(null)),
            employeesStreamProvider('').overrideWith((ref) => Stream.value([])),
            employeeLedgerProvider('missing-id').overrideWith((ref) async =>
                {'grossEarned': 0.0, 'totalPaid': 0.0, 'balance': 0.0}),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const EmployeeDetailScreen(employeeId: 'missing-id'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
          find.text('कर्मचारी नहीं मिला / Employee not found'), findsOneWidget);
    });

    testWidgets(
        'EmployeeDetailScreen supports editing bank_transfer payment cleanly',
        (tester) async {
      final repo = _StubAppRepository(employees: [emp1]);

      const payment = EmployeePaymentsTableData(
        id: 'pay-1',
        employeeId: 'emp-1',
        paymentDate: '2026-10-01',
        amount: 500.0,
        paymentMode: 'bank_transfer',
        paymentType: 'wage',
        createdAt: '2026-10-01T00:00:00Z',
        updatedAt: '2026-10-01T00:00:00Z',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRepositoryProvider.overrideWithValue(repo),
            employeeByIdStreamProvider('emp-1')
                .overrideWith((ref) => Stream.value(emp1)),
            employeesStreamProvider('')
                .overrideWith((ref) => Stream.value([emp1])),
            employeeLedgerProvider('emp-1').overrideWith((ref) async => {
                  'grossEarned': 800.0,
                  'totalPaid': 500.0,
                  'balance': 300.0,
                  'daysPresent': 2,
                  'halfDays': 0,
                }),
            employeeAttendanceStreamProvider('emp-1')
                .overrideWith((ref) => Stream.value(const [])),
            employeePaymentsStreamProvider('emp-1')
                .overrideWith((ref) => Stream.value([payment])),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const EmployeeDetailScreen(employeeId: 'emp-1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('भुगतान / Payments'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('₹500').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('बदलें / Edit'));
      await tester.pumpAndSettle();

      expect(find.text('BANK'), findsOneWidget);
      await tester.tap(find.text('सेव करें / Save'));
      await tester.pumpAndSettle();

      expect(repo.lastUpdatedPaymentMode, equals('bank_transfer'));
      expect(repo.lastUpdatedPaymentAmount, equals(500.0));
    });
  });
}
