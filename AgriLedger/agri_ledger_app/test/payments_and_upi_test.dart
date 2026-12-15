// test/payments_and_upi_test.dart
import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agri_ledger_app/core/theme/app_theme.dart';
import 'package:agri_ledger_app/data/local/local_database.dart';
import 'package:agri_ledger_app/data/models/employee_models.dart';
import 'package:agri_ledger_app/data/remote/supabase_sync_service.dart';
import 'package:agri_ledger_app/data/repositories/app_repository.dart';
import 'package:agri_ledger_app/data/repositories/providers.dart';
import 'package:agri_ledger_app/features/home/screens/home_screen.dart';
import 'package:agri_ledger_app/features/payments/screens/bank_payment_entry_screen.dart';
import 'package:agri_ledger_app/features/payments/screens/payments_screen.dart';
import 'package:agri_ledger_app/services/upi_screenshot_parser.dart';

class _PaymentTestTxExecutor extends TransactionExecutor {
  final _PaymentRecordingExecutor _parent;
  _PaymentTestTxExecutor(this._parent);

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

class _PaymentRecordingExecutor extends QueryExecutor {
  bool _opened = false;
  final List<String> updateSqls = [];
  final List<List<Object?>> insertArgs = [];
  final Map<String, List<Map<String, Object?>>> tables = {
    'beneficiaries_table': [],
    'contacts_table': [],
    'bank_payments_table': [],
    'sync_queue_table': [],
  };
  int batchedCount = 0;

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
    insertArgs.add(args);
    return 1;
  }

  @override
  Future<int> runUpdate(String statement, List<Object?> args) async {
    updateSqls.add(statement);
    return 1;
  }

  @override
  Future<int> runDelete(String statement, List<Object?> args) async => 1;

  @override
  Future<void> runCustom(String statement, [List<Object?>? args]) async {}

  @override
  Future<void> runBatched(BatchedStatements statements) async {
    batchedCount += statements.arguments.length;
  }

  @override
  TransactionExecutor beginTransaction() => _PaymentTestTxExecutor(this);

  @override
  QueryExecutor beginExclusive() => this;
}

class _FakeSync extends SupabaseSyncService {
  final bool shouldSucceed;
  final List<String> calls = [];
  _FakeSync({this.shouldSucceed = true}) : super(null);

  @override
  Future<bool> pushBeneficiary(Map<String, dynamic> data) async {
    calls.add('pushBeneficiary');
    return shouldSucceed;
  }

  @override
  Future<bool> deleteBeneficiary(String id) async {
    calls.add('deleteBeneficiary');
    return shouldSucceed;
  }

  @override
  Future<bool> pushBankPayment(Map<String, dynamic> data) async {
    calls.add('pushBankPayment');
    return shouldSucceed;
  }

  @override
  Future<bool> deleteBankPayment(String id) async {
    calls.add('deleteBankPayment');
    return shouldSucceed;
  }
}

class _WidgetStubRepo extends AppRepository {
  final List<BeneficiariesTableData> beneficiaries;
  final List<ContactsTableData> contacts;
  final List<BankPaymentsTableData> payments;
  String? createdBeneficiaryName;
  String? createdPaymentBeneficiaryId;
  String? createdPaymentContactId;
  String? createdPaymentReceiverName;
  String? createdPaymentReceiverMobile;
  String? createdPaymentSenderName;
  double? createdPaymentAmount;
  String? markedDonePaymentId;

  _WidgetStubRepo({
    this.beneficiaries = const [],
    this.contacts = const [],
    this.payments = const [],
  }) : super(
            local: LocalDatabase(_PaymentRecordingExecutor()),
            supabaseSync: _FakeSync());

  @override
  Future<int> ensureBeneficiariesSeeded({String? rawJson}) async =>
      beneficiaries.length;

  @override
  Future<int> ensureContactsSeeded({String? rawJson}) async => contacts.length;

  @override
  Stream<List<PartiesTableData>> watchParties({String? type}) =>
      Stream.value(const []);

  @override
  Stream<List<TransactionsTableData>> watchRecentTransactions(
          {int limit = 30}) =>
      Stream.value(const []);

  @override
  Future<Map<String, double>> getTodaySummary() async => {
        'purchase': 0,
        'sale': 0,
        'cash_in': 0,
        'cash_out': 0,
        'net': 0,
      };

  @override
  Future<WorkforceSummary> getTodayWorkforceStats() async =>
      const WorkforceSummary(totalEmployees: 0);

  @override
  Stream<int> watchPendingSyncCount() => Stream.value(0);

  @override
  Stream<List<BagMovementsTableData>> watchRecentBagMovements(
          {int limit = 50}) =>
      Stream.value(const []);

  @override
  Future<int> getTotalOutstandingBags() async => 0;

  @override
  Stream<List<EmployeesTableData>> watchEmployees({String? type}) =>
      Stream.value(const []);

  @override
  Stream<List<AttendancesTableData>> watchAttendanceForDate(DateTime date) =>
      Stream.value(const []);

  @override
  Stream<List<BeneficiariesTableData>> watchBeneficiaries() =>
      Stream.value(beneficiaries);

  @override
  Future<List<BeneficiariesTableData>> getBeneficiaries(
          {String? search}) async =>
      beneficiaries;

  @override
  Stream<List<ContactsTableData>> watchContacts() => Stream.value(contacts);

  @override
  Future<List<ContactsTableData>> getContacts({String? search}) async =>
      contacts;

  @override
  Stream<List<BankPaymentsTableData>> watchAllBankPayments() =>
      Stream.value(payments);

  @override
  Future<BeneficiariesTableData?> getBeneficiaryByAccountNumber(
          String accountNumber) async =>
      beneficiaries.where((b) => b.accountNumber == accountNumber).firstOrNull;

  @override
  Future<String> createBeneficiary({
    required String beneficiaryName,
    required String nickName,
    required String accountNumber,
    String? ifscCode,
    String? bankName,
    String? upiId,
    String? phone,
    String? linkedPartyId,
    String? notes,
  }) async {
    createdBeneficiaryName = beneficiaryName;
    return 'new-ben-1';
  }

  @override
  Future<BankPaymentsTableData?> getBankPaymentByUtr(String utr) async => null;

  @override
  Future<String> createBankPayment({
    String? beneficiaryId,
    String? contactId,
    String? receiverName,
    String? receiverMobile,
    String? senderName,
    required double amount,
    required DateTime paymentDate,
    String? paymentTime,
    String status = 'pending',
    String paymentChannel = 'upi',
    String? sourceApp,
    String? utrReference,
    String? upiIdUsed,
    String? screenshotPath,
    String? notes,
  }) async {
    createdPaymentBeneficiaryId = beneficiaryId;
    createdPaymentContactId = contactId;
    createdPaymentReceiverName = receiverName;
    createdPaymentReceiverMobile = receiverMobile;
    createdPaymentSenderName = senderName;
    createdPaymentAmount = amount;
    return 'new-pay-1';
  }

  @override
  Future<void> markBankPaymentDone(String id, {String? utrReference}) async {
    markedDonePaymentId = id;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  SharedPreferences.setMockInitialValues({});

  const benShaligram = BeneficiariesTableData(
    id: 'ben-shaligram',
    beneficiaryName: 'JYOTI TRADERS',
    nickName: 'SHALIGRAM CHOUDHARY',
    accountNumber: '458020110000180',
    isActive: true,
    createdAt: '2026-12-01T00:00:00Z',
    updatedAt: '2026-12-01T00:00:00Z',
    isDeleted: false,
  );

  const benBua = BeneficiariesTableData(
    id: 'ben-bua',
    beneficiaryName: 'PRADIP THAKUR',
    nickName: 'BUA THAKUR',
    accountNumber: '458018210000314',
    isActive: true,
    createdAt: '2026-12-01T00:00:00Z',
    updatedAt: '2026-12-01T00:00:00Z',
    isDeleted: false,
  );

  const benAnjali1 = BeneficiariesTableData(
    id: 'ben-anjali-1',
    beneficiaryName: 'ANJALI KUMARI',
    nickName: 'LAL BHADUR',
    accountNumber: '458020110000176',
    isActive: true,
    createdAt: '2026-12-01T00:00:00Z',
    updatedAt: '2026-12-01T00:00:00Z',
    isDeleted: false,
  );

  const benAnjali2 = BeneficiariesTableData(
    id: 'ben-anjali-2',
    beneficiaryName: 'ANJALI KUMARI',
    nickName: 'LAL BHADUR',
    accountNumber: '458018210002914',
    isActive: true,
    createdAt: '2026-12-01T00:00:00Z',
    updatedAt: '2026-12-01T00:00:00Z',
    isDeleted: false,
  );

  group('Word Beneficiary Seed & CRUD Repository Tests', () {
    test('assets/data/beneficiaries.json contains all 77 Word rows accurately',
        () async {
      final raw = await File('assets/data/beneficiaries.json').readAsString();
      final list =
          (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();

      expect(list.length, equals(77));
      expect(
        list.any((r) =>
            r['beneficiaryName'] == 'Mr. Pradip Thakur' &&
            r['nickName'] == 'BUA THAKUR' &&
            r['accountNumber'] == '42927054281'),
        isTrue,
      );
      expect(
        list.any((r) =>
            r['beneficiaryName'] == 'PRADIP THAKUR' &&
            r['nickName'] == 'BUA THAKUR' &&
            r['accountNumber'] == '458018210000314'),
        isTrue,
      );
      expect(
        list.where((r) => r['beneficiaryName'] == 'ANJALI KUMARI').length,
        equals(2),
      );
      expect(
        list.any((r) =>
            r['beneficiaryName'] == 'NEERAS JHA' &&
            r['accountNumber'] == '2913000100101963'),
        isTrue,
      );

      final rawContacts =
          await File('assets/data/contacts.json').readAsString();
      final contactsList = (jsonDecode(rawContacts) as List<dynamic>)
          .cast<Map<String, dynamic>>();
      expect(contactsList.length, equals(979));
      expect(
        contactsList.any(
            (c) => c['name'] == 'Jagannath Jha' && c['phone'] == '7461030050'),
        isTrue,
      );

      final exec = _PaymentRecordingExecutor();
      final db = LocalDatabase(exec);
      final repo = AppRepository(local: db, supabaseSync: _FakeSync());
      final seeded = await repo.ensureBeneficiariesSeeded(rawJson: raw);
      final seededContacts =
          await repo.ensureContactsSeeded(rawJson: rawContacts);
      expect(seeded, equals(77));
      expect(seededContacts, equals(979));
      expect(exec.batchedCount, equals(77 + 979));
      await db.close();
    });

    test('Beneficiary & BankPayment updates use partial SQL UPDATE statements',
        () async {
      final exec = _PaymentRecordingExecutor();
      exec.tables['beneficiaries_table']!.add({
        'id': 'ben-1',
        'beneficiary_name': 'PRADIP THAKUR',
        'nick_name': 'BUA THAKUR',
        'account_number': '458018210000314',
        'ifsc_code': null,
        'bank_name': null,
        'upi_id': null,
        'phone': null,
        'linked_party_id': null,
        'notes': null,
        'is_active': 1,
        'created_at': '2026-12-01T00:00:00Z',
        'updated_at': '2026-12-01T00:00:00Z',
        'synced_at': '2026-12-01T00:00:00Z',
        'is_deleted': 0,
      });
      exec.tables['bank_payments_table']!.add({
        'id': 'bp-1',
        'beneficiary_id': 'ben-1',
        'amount': 5000.0,
        'payment_date': '2026-12-13',
        'payment_time': '10:00:00',
        'status': 'pending',
        'payment_channel': 'upi',
        'source_app': 'Manual',
        'utr_reference': null,
        'upi_id_used': null,
        'screenshot_path': null,
        'notes': null,
        'created_at': '2026-12-13T10:00:00Z',
        'updated_at': '2026-12-13T10:00:00Z',
        'synced_at': null,
        'is_deleted': 0,
      });

      final db = LocalDatabase(exec);
      final sync = _FakeSync(shouldSucceed: false);
      final repo = AppRepository(local: db, supabaseSync: sync);

      await repo.updateBeneficiary(
        'ben-1',
        beneficiaryName: 'PRADIP THAKUR',
        nickName: 'BUA THAKUR BOI',
        accountNumber: '458018210000314',
      );
      expect(
        exec.updateSqls.any((s) => s.contains('UPDATE "beneficiaries_table"')),
        isTrue,
      );

      await repo.markBankPaymentDone('bp-1', utrReference: '434812345678');
      expect(
        exec.updateSqls.any((s) => s.contains('UPDATE "bank_payments_table"')),
        isTrue,
      );
      expect(
        exec.insertArgs.any((a) => a.contains('beneficiary')),
        isTrue,
      );
      expect(
        exec.insertArgs.any((a) => a.contains('bank_payment')),
        isTrue,
      );
      await db.close();
    });

    test('Dashboard summary counts Today, Yesterday & Older Pending accurately',
        () {
      final now = DateTime(2026, 12, 13, 22, 0);
      final list = [
        const BankPaymentsTableData(
          id: 'p1',
          beneficiaryId: 'ben-bua',
          amount: 10000,
          paymentDate: '2026-12-13',
          status: 'done',
          paymentChannel: 'upi',
          createdAt: '2026-12-13T12:00:00Z',
          updatedAt: '2026-12-13T12:00:00Z',
          isDeleted: false,
        ),
        const BankPaymentsTableData(
          id: 'p2',
          beneficiaryId: 'ben-shaligram',
          amount: 4000,
          paymentDate: '2026-12-13',
          status: 'pending',
          paymentChannel: 'neft',
          createdAt: '2026-12-13T11:00:00Z',
          updatedAt: '2026-12-13T11:00:00Z',
          isDeleted: false,
        ),
        const BankPaymentsTableData(
          id: 'p3',
          beneficiaryId: 'ben-bua',
          amount: 6000,
          paymentDate: '2026-12-12',
          status: 'done',
          paymentChannel: 'upi',
          createdAt: '2026-12-12T15:00:00Z',
          updatedAt: '2026-12-12T15:00:00Z',
          isDeleted: false,
        ),
        const BankPaymentsTableData(
          id: 'p4',
          beneficiaryId: 'ben-anjali-1',
          amount: 2500,
          paymentDate: '2026-12-12',
          status: 'pending',
          paymentChannel: 'upi',
          createdAt: '2026-12-12T09:00:00Z',
          updatedAt: '2026-12-12T09:00:00Z',
          isDeleted: false,
        ),
        const BankPaymentsTableData(
          id: 'p5',
          beneficiaryId: 'ben-anjali-2',
          amount: 1500,
          paymentDate: '2026-12-10',
          status: 'pending',
          paymentChannel: 'upi',
          createdAt: '2026-12-10T09:00:00Z',
          updatedAt: '2026-12-10T09:00:00Z',
          isDeleted: false,
        ),
      ];

      final summary = BankPaymentDashboardSummary.fromPayments(list, now: now);
      expect(summary.todayDoneCount, equals(1));
      expect(summary.todayDoneAmount, equals(10000));
      expect(summary.todayPendingCount, equals(1));
      expect(summary.todayPendingAmount, equals(4000));
      expect(summary.yesterdayDoneCount, equals(1));
      expect(summary.yesterdayDoneAmount, equals(6000));
      expect(summary.yesterdayPendingCount, equals(1));
      expect(summary.yesterdayPendingAmount, equals(2500));
      expect(summary.olderPendingCount, equals(1));
      expect(summary.olderPendingAmount, equals(1500));
      expect(summary.lastPaymentByBeneficiary['ben-bua']?.id, equals('p1'));
    });
  });

  group('UpiScreenshotParser (PhonePe, GPay, Paytm OCR)', () {
    final allBens = [benShaligram, benBua, benAnjali1, benAnjali2];

    test('Parses PhonePe receipt and uniquely matches beneficiary', () {
      const phonePeOcr = '''
PhonePe
Transaction Successful
13 Dec 2026 at 09:45 PM
Paid to
SHALIGRAM CHOUDHARY
₹15,000
Banking Name : JYOTI TRADERS
shaligram@ybl
Transfer Details
Transaction ID
T2612132145123456
UTR: 434812345678
Credited to XXXXXX0180
''';
      final res = UpiScreenshotParser.parse(phonePeOcr, allBens);
      expect(res.sourceApp, equals('PhonePe'));
      expect(res.status, equals('done'));
      expect(res.amount, equals(15000.0));
      expect(res.utrReference, equals('434812345678'));
      expect(res.accountLast4, equals('0180'));
      expect(res.paymentDate, equals(DateTime(2026, 12, 13)));
      expect(res.bestMatch?.beneficiary.id, equals('ben-shaligram'));
      expect(res.isHighConfidenceUniqueMatch, isTrue);
    });

    test('Flags ambiguity when two accounts share identical name/nickname', () {
      const gpayAmbiguous = '''
Google Pay
To ANJALI KUMARI
₹2,500
Completed
13 Dec 2026, 4:10 pm
UPI transaction ID
434877665544
''';
      final res = UpiScreenshotParser.parse(gpayAmbiguous, allBens);
      expect(res.sourceApp, equals('Google Pay'));
      expect(res.amount, equals(2500.0));
      expect(res.utrReference, equals('434877665544'));
      expect(res.candidates.length, greaterThanOrEqualTo(2));
      expect(res.isHighConfidenceUniqueMatch, isFalse);
    });

    test('Disambiguates dual-account beneficiary via masked last 4 digits', () {
      const gpayWithLast4 = '''
Google Pay
To ANJALI KUMARI
₹2,500
Completed
Credited to account ending 2914
UPI transaction ID
434877665599
''';
      final res = UpiScreenshotParser.parse(gpayWithLast4, allBens);
      expect(res.accountLast4, equals('2914'));
      expect(res.bestMatch?.beneficiary.id, equals('ben-anjali-2'));
      expect(res.isHighConfidenceUniqueMatch, isTrue);
    });

    test('Extracts receiver, mobile, sender, UPI & UTR and matches CSV contact',
        () {
      const contactAjay = ContactsTableData(
        id: 'contact-ajay',
        name: 'Ajay Sah',
        phone: '8292908325',
        isActive: true,
        createdAt: '2026-12-01T00:00:00Z',
        updatedAt: '2026-12-01T00:00:00Z',
        isDeleted: false,
      );
      const receipt = '''
PhonePe
Transaction Successful
15 Dec 2026 at 08:05 AM
Paid to
Ajay Sah
₹8,500
8292908325@ybl
Transfer Details
Debited from
BHOLA CHOUDHARY
State Bank of India - XX4321
UTR: 670756991122
''';
      final parsed = UpiScreenshotParser.parse(
        receipt,
        allBens,
        contacts: [contactAjay],
      );
      expect(parsed.payeeName, equals('Ajay Sah'));
      expect(parsed.resolvedReceiverMobile, equals('8292908325'));
      expect(parsed.amount, equals(8500.0));
      expect(parsed.senderName, equals('BHOLA CHOUDHARY'));
      expect(parsed.sourceApp, equals('PhonePe'));
      expect(parsed.upiId, equals('8292908325@ybl'));
      expect(parsed.utrReference, equals('670756991122'));
      expect(parsed.bestContactMatch?.contact.id, equals('contact-ajay'));
      expect(parsed.isHighConfidenceUniqueMatch, isTrue);
    });

    test('Detects Paytm Pending & Failed statuses accurately', () {
      const paytmPending = '''
Paytm
Payment Pending
Money sent to BUA THAKUR
₹3,250.50
UPI Ref No: 434899887766
''';
      final p = UpiScreenshotParser.parse(paytmPending, allBens);
      expect(p.sourceApp, equals('Paytm'));
      expect(p.status, equals('pending'));
      expect(p.amount, equals(3250.5));
      expect(p.bestMatch?.beneficiary.id, equals('ben-bua'));

      const failedText = '''
PhonePe
Payment Failed
Paid to BUA THAKUR
₹5,000
''';
      final f = UpiScreenshotParser.parse(failedText, allBens);
      expect(f.status, equals('failed'));
      expect(f.isHighConfidenceUniqueMatch, isFalse);
    });
  });

  group('Payments UI & Homepage Report Navigation Widget Tests', () {
    testWidgets('HomeScreen shows Reports card and Pay bottom nav item',
        (tester) async {
      final repo = _WidgetStubRepo(beneficiaries: [benBua]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.bar_chart_rounded), findsWidgets);
      expect(find.text('भुगतान'), findsOneWidget);

      final reportCard = find.text('📊 रिपोर्ट और हिसाब / Reports');
      await tester.scrollUntilVisible(
        reportCard,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(reportCard, findsOneWidget);
      // Unmount widget tree before test end to flush Drift QueryStream timers cleanly
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets(
        'PaymentsScreen displays Today/Yesterday stats, Last Transaction, and filters',
        (tester) async {
      final todayStr = BankPaymentDashboardSummary.formatYmd(DateTime.now());
      final yesterdayStr = BankPaymentDashboardSummary.formatYmd(
        DateTime.now().subtract(const Duration(days: 1)),
      );

      final pToday = BankPaymentsTableData(
        id: 'pay-today',
        beneficiaryId: 'ben-bua',
        receiverName: 'BUA THAKUR',
        receiverMobile: '9876543210',
        senderName: 'Bhola Traders',
        amount: 7500,
        paymentDate: todayStr,
        status: 'pending',
        paymentChannel: 'upi',
        sourceApp: 'PhonePe',
        upiIdUsed: '9876543210@ybl',
        utrReference: '670756281253',
        createdAt: '${todayStr}T10:00:00Z',
        updatedAt: '${todayStr}T10:00:00Z',
        isDeleted: false,
      );
      final pYesterday = BankPaymentsTableData(
        id: 'pay-yest',
        beneficiaryId: 'ben-shaligram',
        amount: 12000,
        paymentDate: yesterdayStr,
        status: 'done',
        paymentChannel: 'upi',
        sourceApp: 'Google Pay',
        createdAt: '${yesterdayStr}T10:00:00Z',
        updatedAt: '${yesterdayStr}T10:00:00Z',
        isDeleted: false,
      );
      const sampleContact = ContactsTableData(
        id: 'c-1',
        name: 'Jagannath Jha',
        phone: '7461030050',
        isActive: true,
        createdAt: '2026-12-01T00:00:00Z',
        updatedAt: '2026-12-01T00:00:00Z',
        isDeleted: false,
      );

      final repo = _WidgetStubRepo(
        beneficiaries: [benBua, benShaligram],
        contacts: [sampleContact],
        payments: [pToday, pYesterday],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const PaymentsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('आज / Today'), findsWidgets);
      expect(find.text('कल / Yesterday'), findsWidgets);
      expect(find.text('1 Pending'), findsWidgets);
      expect(find.text('1 Done'), findsWidgets);
      expect(find.text('From: Bhola Traders'), findsOneWidget);
      expect(find.textContaining('📱 9876543210'), findsOneWidget);
      expect(find.textContaining('UTR 670756281253'), findsOneWidget);

      // Switch to Bank Directory tab and verify Last Transaction strip + Add New
      await tester.tap(find.text('बैंक (2)'));
      await tester.pumpAndSettle();
      expect(find.text('BUA THAKUR'), findsOneWidget);
      expect(find.text('Add New'), findsOneWidget);
      expect(find.textContaining('Last:'), findsWidgets);

      // Switch to Contacts tab and verify CSV/contact entry
      await tester.tap(find.text('संपर्क (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Jagannath Jha'), findsOneWidget);
      expect(find.textContaining('7461030050'), findsOneWidget);
    });

    testWidgets(
        'BankPaymentEntryScreen shows inline Last Transaction and saves',
        (tester) async {
      final todayStr = BankPaymentDashboardSummary.formatYmd(DateTime.now());
      final lastPay = BankPaymentsTableData(
        id: 'pay-last',
        beneficiaryId: 'ben-bua',
        amount: 3000,
        paymentDate: todayStr,
        status: 'done',
        paymentChannel: 'upi',
        createdAt: '${todayStr}T08:00:00Z',
        updatedAt: '${todayStr}T08:00:00Z',
        isDeleted: false,
      );
      final repo = _WidgetStubRepo(
        beneficiaries: [benBua],
        payments: [lastPay],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const BankPaymentEntryScreen(initialBeneficiary: benBua),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Last Transaction:'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '4500');
      final saveBtn = find.text('सेव करें / Save Payment');
      await tester.scrollUntilVisible(
        saveBtn,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(repo.createdPaymentBeneficiaryId, equals('ben-bua'));
      expect(repo.createdPaymentReceiverName, equals('BUA THAKUR'));
      expect(repo.createdPaymentAmount, equals(4500.0));
    });
  });
}
