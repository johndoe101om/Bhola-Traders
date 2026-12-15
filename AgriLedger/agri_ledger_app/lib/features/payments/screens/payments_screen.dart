// lib/features/payments/screens/payments_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';
import '../../../services/upi_share_service.dart';
import '../widgets/upi_screenshot_import_sheet.dart';
import 'add_beneficiary_screen.dart';
import 'add_contact_screen.dart';
import 'bank_payment_entry_screen.dart';
import 'beneficiary_detail_screen.dart';
import 'contact_detail_screen.dart';

enum _DateFilterMode { all, today, yesterday, custom }

class PaymentsScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;

  const PaymentsScreen({super.key, this.initialTabIndex = 0});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _txnSearchCtrl = TextEditingController();
  final _benSearchCtrl = TextEditingController();
  final _contactSearchCtrl = TextEditingController();

  _DateFilterMode _dateFilter = _DateFilterMode.all;
  DateTime _customDate = DateTime.now();
  String _statusFilter = 'all'; // 'all' | 'pending' | 'done'
  String? _revealedAccountBeneficiaryId;
  bool _autoSaveEnabled = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    _tabCtrl.addListener(() {
      if (mounted) setState(() {});
    });
    _loadAutoSavePref();
  }

  Future<void> _loadAutoSavePref() async {
    final val = await ref.read(upiShareServiceProvider).isAutoSaveEnabled();
    if (mounted) setState(() => _autoSaveEnabled = val);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _txnSearchCtrl.dispose();
    _benSearchCtrl.dispose();
    _contactSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _importFromGallery() async {
    final path =
        await ref.read(upiShareServiceProvider).pickScreenshotFromGallery();
    if (path != null && mounted) {
      await UpiImportCoordinator.handleImagePath(context, ref, path);
    }
  }

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _customDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && mounted) {
      setState(() {
        _customDate = picked;
        _dateFilter = _DateFilterMode.custom;
      });
    }
  }

  Future<void> _editDefaultSenderName() async {
    final shareService = ref.read(upiShareServiceProvider);
    final current = await shareService.getDefaultSenderName();
    if (!mounted) return;
    final ctrl = TextEditingController(text: current);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('भेजने वाले का नाम / Default Sender Name'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Sender Name',
            hintText: 'e.g. Bhola Choudhary',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('रद्द करें / Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(88, 42)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('सेव / Save'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await shareService.setDefaultSenderName(ctrl.text);
      if (mounted) {
        showSuccess(context, 'Default Sender Name updated');
      }
    }
    ctrl.dispose();
  }

  void _applyQuickFilter({
    required _DateFilterMode dateMode,
    required String status,
  }) {
    setState(() {
      _dateFilter = dateMode;
      _statusFilter = status;
    });
    if (_tabCtrl.index != 0) {
      _tabCtrl.animateTo(0);
    }
  }

  void _shareFilteredReport(
    List<BankPaymentsTableData> txns,
    Map<String, BeneficiariesTableData> benMap,
    Map<String, ContactsTableData> contactMap,
  ) {
    if (txns.isEmpty) {
      showError(context, 'शेयर करने के लिए कोई डेटा नहीं / No rows to share');
      return;
    }
    final buf = StringBuffer('Bhola Traders — Bank Payment Summary\n');
    double total = 0;
    for (final p in txns) {
      total += p.amount;
      final ben = p.beneficiaryId == null ? null : benMap[p.beneficiaryId];
      final contact = p.contactId == null ? null : contactMap[p.contactId];
      final recName =
          p.receiverName ?? ben?.nickName ?? contact?.name ?? 'Unknown';
      final mobile = p.receiverMobile ?? ben?.phone ?? contact?.phone;
      final acc = ben?.accountNumber ?? '';
      final tail = acc.length > 4 ? acc.substring(acc.length - 4) : acc;
      buf.writeln(
        '• $recName'
        '${mobile != null ? ' ($mobile)' : ''}'
        '${tail.isNotEmpty ? ' [••$tail]' : ''}: '
        '${formatRupees(p.amount)} [${p.status.toUpperCase()}] (${p.paymentDate})'
        '${p.senderName != null ? ' From:${p.senderName}' : ''}'
        '${p.sourceApp != null ? ' via ${p.sourceApp}' : ''}'
        '${p.utrReference != null ? ' UTR:${p.utrReference}' : ''}',
      );
    }
    buf.writeln('Total: ${formatRupees(total)} (${txns.length} txns)');
    SharePlus.instance.share(ShareParams(text: buf.toString()));
  }

  @override
  Widget build(BuildContext context) {
    final beneficiaries =
        ref.watch(beneficiariesStreamProvider).valueOrNull ?? const [];
    final contacts = ref.watch(contactsStreamProvider).valueOrNull ?? const [];
    final payments =
        ref.watch(allBankPaymentsStreamProvider).valueOrNull ?? const [];
    final summary = ref.watch(bankPaymentSummaryProvider);

    final benById = {for (final b in beneficiaries) b.id: b};
    final contactById = {for (final c in contacts) c.id: c};

    final now = DateTime.now();
    final todayStr = BankPaymentDashboardSummary.formatYmd(now);
    final yesterdayStr = BankPaymentDashboardSummary.formatYmd(
      now.subtract(const Duration(days: 1)),
    );
    final customStr = BankPaymentDashboardSummary.formatYmd(_customDate);

    final txnQuery = _txnSearchCtrl.text.trim().toLowerCase();
    final filteredTxns = payments.where((p) {
      if (_dateFilter == _DateFilterMode.today && p.paymentDate != todayStr) {
        return false;
      }
      if (_dateFilter == _DateFilterMode.yesterday &&
          p.paymentDate != yesterdayStr) {
        return false;
      }
      if (_dateFilter == _DateFilterMode.custom && p.paymentDate != customStr) {
        return false;
      }
      if (_statusFilter != 'all' && p.status != _statusFilter) {
        return false;
      }
      if (txnQuery.isNotEmpty) {
        final ben = p.beneficiaryId == null ? null : benById[p.beneficiaryId];
        final contact = p.contactId == null ? null : contactById[p.contactId];
        final matchesBen = ben != null &&
            (ben.nickName.toLowerCase().contains(txnQuery) ||
                ben.beneficiaryName.toLowerCase().contains(txnQuery) ||
                ben.accountNumber.toLowerCase().contains(txnQuery) ||
                (ben.phone?.toLowerCase().contains(txnQuery) ?? false));
        final matchesContact = contact != null &&
            (contact.name.toLowerCase().contains(txnQuery) ||
                contact.phone.toLowerCase().contains(txnQuery));
        final matchesRow =
            (p.receiverName?.toLowerCase().contains(txnQuery) ?? false) ||
                (p.receiverMobile?.toLowerCase().contains(txnQuery) ?? false) ||
                (p.senderName?.toLowerCase().contains(txnQuery) ?? false) ||
                (p.upiIdUsed?.toLowerCase().contains(txnQuery) ?? false) ||
                (p.sourceApp?.toLowerCase().contains(txnQuery) ?? false) ||
                (p.utrReference?.toLowerCase().contains(txnQuery) ?? false) ||
                (p.notes?.toLowerCase().contains(txnQuery) ?? false);
        if (!matchesBen && !matchesContact && !matchesRow) return false;
      }
      return true;
    }).toList();

    final benQuery = _benSearchCtrl.text.trim().toLowerCase();
    final filteredBeneficiaries = beneficiaries.where((b) {
      if (benQuery.isEmpty) return true;
      return b.nickName.toLowerCase().contains(benQuery) ||
          b.beneficiaryName.toLowerCase().contains(benQuery) ||
          b.accountNumber.toLowerCase().contains(benQuery) ||
          (b.phone?.toLowerCase().contains(benQuery) ?? false) ||
          (b.bankName?.toLowerCase().contains(benQuery) ?? false);
    }).toList();

    final contactQuery = _contactSearchCtrl.text.trim().toLowerCase();
    final filteredContacts = contacts.where((c) {
      if (contactQuery.isEmpty) return true;
      return c.name.toLowerCase().contains(contactQuery) ||
          c.phone.toLowerCase().contains(contactQuery) ||
          (c.altPhone?.toLowerCase().contains(contactQuery) ?? false) ||
          (c.organization?.toLowerCase().contains(contactQuery) ?? false);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('💳 बैंक भुगतान / Payments'),
        actions: [
          IconButton(
            tooltip: 'Scan UPI Screenshot',
            icon: const Icon(Icons.document_scanner_rounded),
            onPressed: _importFromGallery,
          ),
          IconButton(
            tooltip: _tabCtrl.index == 2 ? 'Add Contact' : 'Add Bank Details',
            icon: const Icon(Icons.person_add_alt_1_rounded),
            onPressed: () {
              if (_tabCtrl.index == 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddContactScreen()),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AddBeneficiaryScreen()),
                );
              }
            },
          ),
          PopupMenuButton<String>(
            onSelected: (val) async {
              if (val == 'toggle_auto') {
                final next = !_autoSaveEnabled;
                await ref
                    .read(upiShareServiceProvider)
                    .setAutoSaveEnabled(next);
                if (!mounted) return;
                setState(() => _autoSaveEnabled = next);
                if (context.mounted) {
                  showSuccess(
                    context,
                    next
                        ? 'Auto-Save ON: Exact shared screenshots save directly'
                        : 'Auto-Save OFF: Review sheet shown before saving',
                  );
                }
              } else if (val == 'default_sender') {
                await _editDefaultSenderName();
              } else if (val == 'share_view') {
                _shareFilteredReport(filteredTxns, benById, contactById);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'toggle_auto',
                child: Row(
                  children: [
                    Icon(
                      _autoSaveEnabled
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('Auto-Save Shared UPI Screenshots'),
                    ),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'default_sender',
                child: Row(
                  children: [
                    Icon(Icons.account_circle_outlined),
                    SizedBox(width: 8),
                    Text('Set Default Sender Name'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'share_view',
                child: Row(
                  children: [
                    Icon(Icons.share_rounded),
                    SizedBox(width: 8),
                    Text('Share Current List'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            Tab(text: 'लेन-देन (${payments.length})'),
            Tab(text: 'बैंक (${beneficiaries.length})'),
            Tab(text: 'संपर्क (${contacts.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_bank_payment_fab',
        onPressed: () {
          if (_tabCtrl.index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddBeneficiaryScreen(),
              ),
            );
          } else if (_tabCtrl.index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddContactScreen(),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BankPaymentEntryScreen(),
              ),
            );
          }
        },
        icon: Icon(
            _tabCtrl.index == 0 ? Icons.add_rounded : Icons.person_add_rounded),
        label: Text(
          _tabCtrl.index == 1
              ? 'नया खाता / Add Bank'
              : _tabCtrl.index == 2
                  ? 'नया संपर्क / Add Contact'
                  : 'नया भुगतान / New',
        ),
      ),
      body: Column(
        children: [
          _TodayYesterdaySummaryHeader(
            summary: summary,
            onTapTodayDone: () => _applyQuickFilter(
              dateMode: _DateFilterMode.today,
              status: 'done',
            ),
            onTapTodayPending: () => _applyQuickFilter(
              dateMode: _DateFilterMode.today,
              status: 'pending',
            ),
            onTapYesterdayDone: () => _applyQuickFilter(
              dateMode: _DateFilterMode.yesterday,
              status: 'done',
            ),
            onTapYesterdayPending: () => _applyQuickFilter(
              dateMode: _DateFilterMode.yesterday,
              status: 'pending',
            ),
            onTapOlderPending: () => _applyQuickFilter(
              dateMode: _DateFilterMode.all,
              status: 'pending',
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                // ── TAB 1: DATE-WISE TRANSACTIONS ──
                _TransactionsTab(
                  txns: filteredTxns,
                  benById: benById,
                  contactById: contactById,
                  searchCtrl: _txnSearchCtrl,
                  dateFilter: _dateFilter,
                  customDate: _customDate,
                  statusFilter: _statusFilter,
                  onSearchChanged: () => setState(() {}),
                  onDateFilterChanged: (mode) {
                    if (mode == _DateFilterMode.custom) {
                      _pickCustomDate();
                    } else {
                      setState(() => _dateFilter = mode);
                    }
                  },
                  onStatusFilterChanged: (s) =>
                      setState(() => _statusFilter = s),
                  onMarkDone: (p) async {
                    await ref
                        .read(appRepositoryProvider)
                        .markBankPaymentDone(p.id);
                    if (context.mounted) {
                      showSuccess(
                          context, 'Done चिह्नित किया गया / Marked Done');
                    }
                  },
                  onDelete: (p) async {
                    final ok = await confirmDialog(
                      context,
                      title: 'हटाएं? / Delete Transaction?',
                      message:
                          'क्या आप ${formatRupees(p.amount)} की यह एंट्री हटाना चाहते हैं?',
                    );
                    if (ok && context.mounted) {
                      await ref
                          .read(appRepositoryProvider)
                          .deleteBankPayment(p.id);
                    }
                  },
                ),

                // ── TAB 2: BENEFICIARY DIRECTORY ──
                _BeneficiariesTab(
                  beneficiaries: filteredBeneficiaries,
                  lastByBen: summary.lastPaymentByBeneficiary,
                  searchCtrl: _benSearchCtrl,
                  revealedId: _revealedAccountBeneficiaryId,
                  onSearchChanged: () => setState(() {}),
                  onToggleReveal: (id) => setState(() {
                    _revealedAccountBeneficiaryId =
                        _revealedAccountBeneficiaryId == id ? null : id;
                  }),
                  onAddDetails: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddBeneficiaryScreen(),
                    ),
                  ),
                ),

                // ── TAB 3: CONTACTS DIRECTORY (CSV + ADDED) ──
                _ContactsTab(
                  contacts: filteredContacts,
                  lastByContact: summary.lastPaymentByContact,
                  searchCtrl: _contactSearchCtrl,
                  onSearchChanged: () => setState(() {}),
                  onAddContact: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddContactScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayYesterdaySummaryHeader extends StatelessWidget {
  final BankPaymentDashboardSummary summary;
  final VoidCallback onTapTodayDone;
  final VoidCallback onTapTodayPending;
  final VoidCallback onTapYesterdayDone;
  final VoidCallback onTapYesterdayPending;
  final VoidCallback onTapOlderPending;

  const _TodayYesterdaySummaryHeader({
    required this.summary,
    required this.onTapTodayDone,
    required this.onTapTodayPending,
    required this.onTapYesterdayDone,
    required this.onTapYesterdayPending,
    required this.onTapOlderPending,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _DayStatusCard(
                  title: 'आज / Today',
                  doneCount: summary.todayDoneCount,
                  doneAmount: summary.todayDoneAmount,
                  pendingCount: summary.todayPendingCount,
                  pendingAmount: summary.todayPendingAmount,
                  onTapDone: onTapTodayDone,
                  onTapPending: onTapTodayPending,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _DayStatusCard(
                  title: 'कल / Yesterday',
                  doneCount: summary.yesterdayDoneCount,
                  doneAmount: summary.yesterdayDoneAmount,
                  pendingCount: summary.yesterdayPendingCount,
                  pendingAmount: summary.yesterdayPendingAmount,
                  onTapDone: onTapYesterdayDone,
                  onTapPending: onTapYesterdayPending,
                ),
              ),
            ],
          ),
          if (summary.olderPendingCount > 0) ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: onTapOlderPending,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        size: 18, color: Colors.amber.shade900),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'पुराने बाकी: ${summary.olderPendingCount} लंबित (${formatRupees(summary.olderPendingAmount)}) / Older Pending',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ),
                    Text(
                      'देखें',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.amber.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayStatusCard extends StatelessWidget {
  final String title;
  final int doneCount;
  final double doneAmount;
  final int pendingCount;
  final double pendingAmount;
  final VoidCallback onTapDone;
  final VoidCallback onTapPending;

  const _DayStatusCard({
    required this.title,
    required this.doneCount,
    required this.doneAmount,
    required this.pendingCount,
    required this.pendingAmount,
    required this.onTapDone,
    required this.onTapPending,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _StatusCountPill(
                  label: 'Done',
                  count: doneCount,
                  amount: doneAmount,
                  color: AppTheme.moneyIn,
                  onTap: onTapDone,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _StatusCountPill(
                  label: 'Pending',
                  count: pendingCount,
                  amount: pendingAmount,
                  color: Colors.orange.shade800,
                  onTap: onTapPending,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusCountPill extends StatelessWidget {
  final String label;
  final int count;
  final double amount;
  final Color color;
  final VoidCallback onTap;

  const _StatusCountPill({
    required this.label,
    required this.count,
    required this.amount,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$count $label',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatRupees(amount),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionsTab extends StatelessWidget {
  final List<BankPaymentsTableData> txns;
  final Map<String, BeneficiariesTableData> benById;
  final Map<String, ContactsTableData> contactById;
  final TextEditingController searchCtrl;
  final _DateFilterMode dateFilter;
  final DateTime customDate;
  final String statusFilter;
  final VoidCallback onSearchChanged;
  final ValueChanged<_DateFilterMode> onDateFilterChanged;
  final ValueChanged<String> onStatusFilterChanged;
  final Future<void> Function(BankPaymentsTableData) onMarkDone;
  final Future<void> Function(BankPaymentsTableData) onDelete;

  const _TransactionsTab({
    required this.txns,
    required this.benById,
    required this.contactById,
    required this.searchCtrl,
    required this.dateFilter,
    required this.customDate,
    required this.statusFilter,
    required this.onSearchChanged,
    required this.onDateFilterChanged,
    required this.onStatusFilterChanged,
    required this.onMarkDone,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
          child: TextField(
            controller: searchCtrl,
            decoration: InputDecoration(
              isDense: true,
              hintText: 'नाम, मोबाइल, Sender, या UTR खोजें / Search...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchCtrl.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        searchCtrl.clear();
                        onSearchChanged();
                      },
                    ),
            ),
            onChanged: (_) => onSearchChanged(),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('सभी तारीख / All'),
                selected: dateFilter == _DateFilterMode.all,
                onSelected: (_) => onDateFilterChanged(_DateFilterMode.all),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('आज / Today'),
                selected: dateFilter == _DateFilterMode.today,
                onSelected: (_) => onDateFilterChanged(_DateFilterMode.today),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('कल / Yesterday'),
                selected: dateFilter == _DateFilterMode.yesterday,
                onSelected: (_) =>
                    onDateFilterChanged(_DateFilterMode.yesterday),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: Text(dateFilter == _DateFilterMode.custom
                    ? DateFormat('dd MMM').format(customDate)
                    : '📅 तारीख चुनें'),
                selected: dateFilter == _DateFilterMode.custom,
                onSelected: (_) => onDateFilterChanged(_DateFilterMode.custom),
              ),
              const SizedBox(width: 10),
              ChoiceChip(
                label: const Text('All Status'),
                selected: statusFilter == 'all',
                onSelected: (_) => onStatusFilterChanged('all'),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('⏳ Pending'),
                selected: statusFilter == 'pending',
                selectedColor: Colors.orange.shade100,
                onSelected: (_) => onStatusFilterChanged('pending'),
              ),
              const SizedBox(width: 6),
              ChoiceChip(
                label: const Text('✅ Done'),
                selected: statusFilter == 'done',
                selectedColor: Colors.green.shade100,
                onSelected: (_) => onStatusFilterChanged('done'),
              ),
            ],
          ),
        ),
        Expanded(
          child: txns.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_long_rounded,
                            size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 10),
                        const Text(
                          'इस फ़िल्टर में कोई भुगतान नहीं / No transactions match filters',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 92),
                  itemCount: txns.length,
                  itemBuilder: (_, idx) {
                    final p = txns[idx];
                    final ben = p.beneficiaryId == null
                        ? null
                        : benById[p.beneficiaryId];
                    final contact =
                        p.contactId == null ? null : contactById[p.contactId];
                    final showHeader =
                        idx == 0 || txns[idx - 1].paymentDate != p.paymentDate;
                    final isDone = p.status == 'done';

                    final receiverDisplay = p.receiverName ??
                        ben?.nickName ??
                        contact?.name ??
                        'Receiver';
                    final mobileDisplay =
                        p.receiverMobile ?? ben?.phone ?? contact?.phone;
                    final acc = ben?.accountNumber ?? '';
                    final tail =
                        acc.length > 4 ? acc.substring(acc.length - 4) : acc;
                    final viaLabel =
                        (p.sourceApp ?? p.paymentChannel).toUpperCase();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showHeader)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
                            child: Text(
                              _friendlyDateHeader(p.paymentDate),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            onTap: () {
                              if (ben != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BeneficiaryDetailScreen(
                                      beneficiaryId: ben.id,
                                    ),
                                  ),
                                );
                              } else if (contact != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ContactDetailScreen(
                                      contactId: contact.id,
                                    ),
                                  ),
                                );
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BankPaymentEntryScreen(
                                      existingPayment: p,
                                    ),
                                  ),
                                );
                              }
                            },
                            leading: CircleAvatar(
                              backgroundColor: isDone
                                  ? Colors.green.shade50
                                  : Colors.orange.shade50,
                              child: Icon(
                                isDone
                                    ? Icons.check_circle_rounded
                                    : Icons.schedule_rounded,
                                color: isDone
                                    ? AppTheme.moneyIn
                                    : Colors.orange.shade800,
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    receiverDisplay,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  formatRupees(p.amount),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15.5,
                                    color: isDone
                                        ? AppTheme.moneyIn
                                        : Colors.orange.shade900,
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (ben != null || mobileDisplay != null)
                                  Text(
                                    '${ben != null ? '${ben.beneficiaryName} ••$tail' : ''}'
                                    '${ben != null && mobileDisplay != null ? ' • ' : ''}'
                                    '${mobileDisplay != null ? '📱 $mobileDisplay' : ''}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                if (p.senderName != null &&
                                    p.senderName!.isNotEmpty)
                                  Text(
                                    'From: ${p.senderName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                Text(
                                  '$viaLabel'
                                  '${p.upiIdUsed != null ? ' (${p.upiIdUsed})' : ''}'
                                  '${p.utrReference != null ? ' • UTR ${p.utrReference}' : ''}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (action) {
                                if (action == 'done') {
                                  onMarkDone(p);
                                } else if (action == 'edit') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BankPaymentEntryScreen(
                                        initialBeneficiary: ben,
                                        initialContact: contact,
                                        existingPayment: p,
                                      ),
                                    ),
                                  );
                                } else if (action == 'delete') {
                                  onDelete(p);
                                }
                              },
                              itemBuilder: (_) => [
                                if (!isDone)
                                  const PopupMenuItem(
                                    value: 'done',
                                    child: Text('✅ Mark Done'),
                                  ),
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('✏️ Edit'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('🗑️ Delete'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  static String _friendlyDateHeader(String ymd) {
    final now = DateTime.now();
    final today = BankPaymentDashboardSummary.formatYmd(now);
    final yesterday = BankPaymentDashboardSummary.formatYmd(
      now.subtract(const Duration(days: 1)),
    );
    if (ymd == today) return 'आज / Today ($ymd)';
    if (ymd == yesterday) return 'कल / Yesterday ($ymd)';
    return formatDateYmd(ymd);
  }
}

class _BeneficiariesTab extends StatelessWidget {
  final List<BeneficiariesTableData> beneficiaries;
  final Map<String, BankPaymentsTableData> lastByBen;
  final TextEditingController searchCtrl;
  final String? revealedId;
  final VoidCallback onSearchChanged;
  final ValueChanged<String> onToggleReveal;
  final VoidCallback onAddDetails;

  const _BeneficiariesTab({
    required this.beneficiaries,
    required this.lastByBen,
    required this.searchCtrl,
    required this.revealedId,
    required this.onSearchChanged,
    required this.onToggleReveal,
    required this.onAddDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchCtrl,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'नाम, उपनाम, फोन या खाता नं. खोजें...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: searchCtrl.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              searchCtrl.clear();
                              onSearchChanged();
                            },
                          ),
                  ),
                  onChanged: (_) => onSearchChanged(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                onPressed: onAddDetails,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add New'),
              ),
            ],
          ),
        ),
        Expanded(
          child: beneficiaries.isEmpty
              ? const Center(
                  child:
                      Text('कोई बैंक खाता नहीं मिला / No bank details found'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 92),
                  itemCount: beneficiaries.length,
                  itemBuilder: (_, idx) {
                    final b = beneficiaries[idx];
                    final lastTxn = lastByBen[b.id];
                    final isRevealed = revealedId == b.id;
                    final displayAcc = isRevealed
                        ? b.accountNumber
                        : _maskAccount(b.accountNumber);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                BeneficiaryDetailScreen(beneficiaryId: b.id),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          b.nickName,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          '${b.beneficiaryName}${b.phone != null ? ' • 📱 ${b.phone}' : ''}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppTheme.textSecondary,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      minimumSize: const Size(0, 36),
                                    ),
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BankPaymentEntryScreen(
                                          initialBeneficiary: b,
                                        ),
                                      ),
                                    ),
                                    icon: const Icon(Icons.send_rounded,
                                        size: 16),
                                    label: const Text('Pay'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'A/c: $displayAcc${b.ifscCode != null && b.ifscCode!.isNotEmpty ? ' • ${b.ifscCode}' : ''}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: isRevealed
                                        ? 'Hide Account'
                                        : 'Show Full Account',
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      isRevealed
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 18,
                                    ),
                                    onPressed: () => onToggleReveal(b.id),
                                  ),
                                  IconButton(
                                    tooltip: 'Copy Account No.',
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.copy_rounded,
                                        size: 18),
                                    onPressed: () {
                                      Clipboard.setData(
                                          ClipboardData(text: b.accountNumber));
                                      showSuccess(
                                        context,
                                        'Account copied (${b.nickName})',
                                      );
                                    },
                                  ),
                                ],
                              ),
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 5),
                                decoration: BoxDecoration(
                                  color: lastTxn == null
                                      ? Colors.grey.shade100
                                      : AppTheme.primary
                                          .withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  lastTxn == null
                                      ? 'Last Transaction: None yet'
                                      : 'Last: ${formatDateYmd(lastTxn.paymentDate)} • ${formatRupees(lastTxn.amount)} (${lastTxn.status == 'done' ? 'Done ✓' : 'Pending ⏳'})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: lastTxn == null
                                        ? AppTheme.textSecondary
                                        : AppTheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  static String _maskAccount(String acc) {
    if (acc.length <= 4) return acc;
    return '${'•' * (acc.length - 4 > 6 ? 6 : acc.length - 4)}${acc.substring(acc.length - 4)}';
  }
}

class _ContactsTab extends StatelessWidget {
  final List<ContactsTableData> contacts;
  final Map<String, BankPaymentsTableData> lastByContact;
  final TextEditingController searchCtrl;
  final VoidCallback onSearchChanged;
  final VoidCallback onAddContact;

  const _ContactsTab({
    required this.contacts,
    required this.lastByContact,
    required this.searchCtrl,
    required this.onSearchChanged,
    required this.onAddContact,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchCtrl,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'नाम या मोबाइल खोजें / Search Contacts...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: searchCtrl.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              searchCtrl.clear();
                              onSearchChanged();
                            },
                          ),
                  ),
                  onChanged: (_) => onSearchChanged(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                onPressed: onAddContact,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add New'),
              ),
            ],
          ),
        ),
        Expanded(
          child: contacts.isEmpty
              ? const Center(
                  child: Text('कोई संपर्क नहीं मिला / No contacts found'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 92),
                  itemCount: contacts.length,
                  itemBuilder: (_, idx) {
                    final c = contacts[idx];
                    final lastTxn = lastByContact[c.id];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ContactDetailScreen(contactId: c.id),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          c.name,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '📱 ${c.phone}'
                                          '${c.altPhone != null ? ' / ${c.altPhone}' : ''}'
                                          '${c.organization != null ? ' • ${c.organization}' : ''}',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppTheme.textSecondary,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Call',
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.call_rounded,
                                        size: 20, color: AppTheme.primary),
                                    onPressed: () {
                                      launchUrl(
                                          Uri(scheme: 'tel', path: c.phone));
                                    },
                                  ),
                                  IconButton(
                                    tooltip: 'Copy Number',
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.copy_rounded,
                                        size: 18),
                                    onPressed: () {
                                      Clipboard.setData(
                                          ClipboardData(text: c.phone));
                                      showSuccess(
                                          context, 'Mobile copied (${c.name})');
                                    },
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 8),
                                      minimumSize: const Size(0, 36),
                                    ),
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BankPaymentEntryScreen(
                                          initialContact: c,
                                        ),
                                      ),
                                    ),
                                    icon: const Icon(Icons.send_rounded,
                                        size: 15),
                                    label: const Text('Pay'),
                                  ),
                                ],
                              ),
                              if (lastTxn != null) ...[
                                const SizedBox(height: 6),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primary
                                        .withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Last: ${formatDateYmd(lastTxn.paymentDate)} • ${formatRupees(lastTxn.amount)} (${lastTxn.status == 'done' ? 'Done ✓' : 'Pending ⏳'})',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
