// lib/data/repositories/providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/biometric_auth_service.dart';
import '../local/local_database.dart';
import '../models/employee_models.dart';
import '../remote/api_service.dart';
import '../remote/supabase_sync_service.dart';
import '../repositories/app_repository.dart';

// ── CORE SINGLETONS ──────────────────────────────────────────────────

final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  final db = LocalDatabase();
  ref.onDispose(db.close);
  return db;
});

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

final supabaseSyncServiceProvider =
    Provider<SupabaseSyncService>((ref) => SupabaseSyncService());

final appRepositoryProvider = Provider<AppRepository>((ref) => AppRepository(
      local: ref.watch(localDatabaseProvider),
      supabaseSync: ref.watch(supabaseSyncServiceProvider),
    ));

// ── PARTIES ──────────────────────────────────────────────────────────

final partiesStreamProvider =
    StreamProvider.family<List<PartiesTableData>, String?>((ref, type) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchParties(type: type == '' ? null : type);
});

final partyByIdStreamProvider =
    StreamProvider.family<PartiesTableData?, String>((ref, partyId) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchPartyById(partyId);
});

final partySearchProvider = StateProvider<String>((ref) => '');

final filteredPartiesProvider =
    FutureProvider.family<List<PartiesTableData>, String?>((ref, type) async {
  final repo = ref.watch(appRepositoryProvider);
  final search = ref.watch(partySearchProvider);
  return repo.getParties(type: type, search: search.isEmpty ? null : search);
});

// ── TRANSACTIONS ─────────────────────────────────────────────────────

final recentTransactionsProvider = StreamProvider((ref) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchRecentTransactions();
});

// ── TODAY SUMMARY ────────────────────────────────────────────────────

final todaySummaryProvider = FutureProvider<Map<String, double>>((ref) {
  // Refresh when transactions change
  ref.watch(recentTransactionsProvider);
  return ref.watch(appRepositoryProvider).getTodaySummary();
});

// ── SYNC ─────────────────────────────────────────────────────────────

final syncCountProvider = StreamProvider<int>((ref) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchPendingSyncCount();
});

// ── BAGS ─────────────────────────────────────────────────────────────

final recentBagMovementsProvider = StreamProvider((ref) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchRecentBagMovements();
});

final partyTransactionsStreamProvider =
    StreamProvider.family<List<TransactionsTableData>, String>((ref, partyId) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchTransactionsForParty(partyId);
});

final partyBagMovementsStreamProvider =
    StreamProvider.family<List<BagMovementsTableData>, String>((ref, partyId) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchBagMovementsForParty(partyId);
});

// ── PARTY BALANCE (per-party) ─────────────────────────────────────────

final partyBalanceProvider =
    FutureProvider.family<double, String>((ref, partyId) {
  ref.watch(recentTransactionsProvider); // auto-refresh on new txn
  return ref.watch(appRepositoryProvider).getBalanceForParty(partyId);
});

final partyBagsProvider = FutureProvider.family<int, String>((ref, partyId) {
  ref.watch(recentBagMovementsProvider); // auto-refresh on new bag movement
  return ref.watch(appRepositoryProvider).getBagsOutstanding(partyId);
});

final totalOutstandingBagsProvider = FutureProvider<int>((ref) {
  ref.watch(recentBagMovementsProvider); // auto-refresh on new bag movement
  return ref.watch(appRepositoryProvider).getTotalOutstandingBags();
});

// ── AUTH & APP LOCK ──────────────────────────────────────────────────

final isAuthenticatedProvider = StateProvider<bool>((ref) => false);

final isAppOverlayLockedProvider = StateProvider<bool>((ref) => false);

final biometricAuthServiceProvider = Provider<BiometricAuthService>(
  (ref) => LocalBiometricAuthService(guard: ref.watch(appLockGuardProvider)),
);

final biometricAvailabilityProvider =
    FutureProvider<BiometricAvailability>((ref) {
  return ref.watch(biometricAuthServiceProvider).checkAvailability();
});

final biometricLockEnabledProvider = FutureProvider<bool>((ref) {
  return ref.watch(appLockPreferencesProvider).isBiometricEnabled();
});

final appLockTimeoutProvider = FutureProvider<AppLockTimeout>((ref) {
  return ref.watch(appLockPreferencesProvider).getLockTimeout();
});

// ── EMPLOYEES ────────────────────────────────────────────────────────

final employeesStreamProvider =
    StreamProvider.family<List<EmployeesTableData>, String?>((ref, type) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchEmployees(type: type == '' ? null : type);
});

final leftEmployeesStreamProvider =
    StreamProvider<List<EmployeesTableData>>((ref) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchLeftEmployees();
});

final employeeByIdStreamProvider =
    StreamProvider.family<EmployeesTableData?, String>((ref, id) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchEmployeeById(id);
});

final employeeSearchProvider = StateProvider<String>((ref) => '');

final filteredEmployeesProvider =
    FutureProvider.family<List<EmployeesTableData>, String?>((ref, type) async {
  final repo = ref.watch(appRepositoryProvider);
  final search = ref.watch(employeeSearchProvider);
  return repo.getEmployees(
      type: type == '' ? null : type, search: search.isEmpty ? null : search);
});

// ── ATTENDANCE ───────────────────────────────────────────────────────

final selectedAttendanceDateProvider =
    StateProvider<DateTime>((ref) => DateTime.now());

final attendanceForDateStreamProvider =
    StreamProvider.family<List<AttendancesTableData>, DateTime>((ref, date) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchAttendanceForDate(date);
});

final employeeAttendanceStreamProvider =
    StreamProvider.family<List<AttendancesTableData>, String>(
        (ref, employeeId) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchAttendanceForEmployee(employeeId);
});

// ── EMPLOYEE PAYMENTS ────────────────────────────────────────────────

final employeePaymentsStreamProvider =
    StreamProvider.family<List<EmployeePaymentsTableData>, String>(
        (ref, employeeId) {
  final repo = ref.watch(appRepositoryProvider);
  return repo.watchPaymentsForEmployee(employeeId);
});

// ── WORKFORCE & WAGE STATS ───────────────────────────────────────────

final todayWorkforceStatsProvider =
    FutureProvider<WorkforceSummary>((ref) async {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  ref.watch(attendanceForDateStreamProvider(today));
  ref.watch(employeesStreamProvider(''));
  return ref.watch(appRepositoryProvider).getTodayWorkforceStats();
});

final employeeLedgerProvider =
    FutureProvider.family<Map<String, dynamic>, String>(
        (ref, employeeId) async {
  ref.watch(employeeAttendanceStreamProvider(employeeId));
  ref.watch(employeePaymentsStreamProvider(employeeId));
  return ref.watch(appRepositoryProvider).getEmployeeLedger(employeeId);
});

// ── BANK BENEFICIARIES & PAYMENTS ────────────────────────────────────

final beneficiariesSeedProvider = FutureProvider<int>((ref) async {
  return ref.watch(appRepositoryProvider).ensureBeneficiariesSeeded();
});

final contactsSeedProvider = FutureProvider<int>((ref) async {
  return ref.watch(appRepositoryProvider).ensureContactsSeeded();
});

final beneficiariesStreamProvider =
    StreamProvider<List<BeneficiariesTableData>>((ref) {
  ref.watch(beneficiariesSeedProvider);
  return ref.watch(appRepositoryProvider).watchBeneficiaries();
});

final contactsStreamProvider = StreamProvider<List<ContactsTableData>>((ref) {
  ref.watch(contactsSeedProvider);
  return ref.watch(appRepositoryProvider).watchContacts();
});

final allBankPaymentsStreamProvider =
    StreamProvider<List<BankPaymentsTableData>>((ref) {
  return ref.watch(appRepositoryProvider).watchAllBankPayments();
});

final beneficiaryPaymentsStreamProvider =
    StreamProvider.family<List<BankPaymentsTableData>, String>(
        (ref, beneficiaryId) {
  return ref
      .watch(appRepositoryProvider)
      .watchBankPaymentsForBeneficiary(beneficiaryId);
});

final contactPaymentsStreamProvider =
    StreamProvider.family<List<BankPaymentsTableData>, String>(
        (ref, contactId) {
  return ref
      .watch(appRepositoryProvider)
      .watchBankPaymentsForContact(contactId);
});

class BankPaymentDashboardSummary {
  final int todayDoneCount;
  final double todayDoneAmount;
  final int todayPendingCount;
  final double todayPendingAmount;
  final int yesterdayDoneCount;
  final double yesterdayDoneAmount;
  final int yesterdayPendingCount;
  final double yesterdayPendingAmount;
  final int olderPendingCount;
  final double olderPendingAmount;
  final Map<String, BankPaymentsTableData> lastPaymentByBeneficiary;
  final Map<String, BankPaymentsTableData> lastPaymentByContact;

  const BankPaymentDashboardSummary({
    required this.todayDoneCount,
    required this.todayDoneAmount,
    required this.todayPendingCount,
    required this.todayPendingAmount,
    required this.yesterdayDoneCount,
    required this.yesterdayDoneAmount,
    required this.yesterdayPendingCount,
    required this.yesterdayPendingAmount,
    required this.olderPendingCount,
    required this.olderPendingAmount,
    required this.lastPaymentByBeneficiary,
    this.lastPaymentByContact = const {},
  });

  static const empty = BankPaymentDashboardSummary(
    todayDoneCount: 0,
    todayDoneAmount: 0,
    todayPendingCount: 0,
    todayPendingAmount: 0,
    yesterdayDoneCount: 0,
    yesterdayDoneAmount: 0,
    yesterdayPendingCount: 0,
    yesterdayPendingAmount: 0,
    olderPendingCount: 0,
    olderPendingAmount: 0,
    lastPaymentByBeneficiary: {},
    lastPaymentByContact: {},
  );

  static String formatYmd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static bool _isNewerPayment(
    BankPaymentsTableData candidate,
    BankPaymentsTableData? existing,
  ) {
    if (existing == null) return true;
    final cmpDate = candidate.paymentDate.compareTo(existing.paymentDate);
    if (cmpDate != 0) return cmpDate > 0;
    return candidate.createdAt.compareTo(existing.createdAt) > 0;
  }

  factory BankPaymentDashboardSummary.fromPayments(
    List<BankPaymentsTableData> payments, {
    DateTime? now,
  }) {
    final clock = now ?? DateTime.now();
    final todayStr = formatYmd(clock);
    final yesterdayStr = formatYmd(clock.subtract(const Duration(days: 1)));

    int todayDoneCount = 0;
    double todayDoneAmount = 0;
    int todayPendingCount = 0;
    double todayPendingAmount = 0;
    int yesterdayDoneCount = 0;
    double yesterdayDoneAmount = 0;
    int yesterdayPendingCount = 0;
    double yesterdayPendingAmount = 0;
    int olderPendingCount = 0;
    double olderPendingAmount = 0;
    final lastByBen = <String, BankPaymentsTableData>{};
    final lastByContact = <String, BankPaymentsTableData>{};

    for (final p in payments) {
      if (p.beneficiaryId != null &&
          _isNewerPayment(p, lastByBen[p.beneficiaryId!])) {
        lastByBen[p.beneficiaryId!] = p;
      }
      if (p.contactId != null &&
          _isNewerPayment(p, lastByContact[p.contactId!])) {
        lastByContact[p.contactId!] = p;
      }

      final isDone = p.status == 'done';
      if (p.paymentDate == todayStr) {
        if (isDone) {
          todayDoneCount++;
          todayDoneAmount += p.amount;
        } else {
          todayPendingCount++;
          todayPendingAmount += p.amount;
        }
      } else if (p.paymentDate == yesterdayStr) {
        if (isDone) {
          yesterdayDoneCount++;
          yesterdayDoneAmount += p.amount;
        } else {
          yesterdayPendingCount++;
          yesterdayPendingAmount += p.amount;
        }
      } else if (!isDone && p.paymentDate.compareTo(yesterdayStr) < 0) {
        olderPendingCount++;
        olderPendingAmount += p.amount;
      }
    }

    return BankPaymentDashboardSummary(
      todayDoneCount: todayDoneCount,
      todayDoneAmount: todayDoneAmount,
      todayPendingCount: todayPendingCount,
      todayPendingAmount: todayPendingAmount,
      yesterdayDoneCount: yesterdayDoneCount,
      yesterdayDoneAmount: yesterdayDoneAmount,
      yesterdayPendingCount: yesterdayPendingCount,
      yesterdayPendingAmount: yesterdayPendingAmount,
      olderPendingCount: olderPendingCount,
      olderPendingAmount: olderPendingAmount,
      lastPaymentByBeneficiary: lastByBen,
      lastPaymentByContact: lastByContact,
    );
  }
}

final bankPaymentSummaryProvider = Provider<BankPaymentDashboardSummary>((ref) {
  final asyncPayments = ref.watch(allBankPaymentsStreamProvider);
  return asyncPayments.maybeWhen(
    data: (payments) => BankPaymentDashboardSummary.fromPayments(payments),
    orElse: () => BankPaymentDashboardSummary.empty,
  );
});
