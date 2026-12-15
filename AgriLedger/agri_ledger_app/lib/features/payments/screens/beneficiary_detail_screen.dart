// lib/features/payments/screens/beneficiary_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';
import 'add_beneficiary_screen.dart';
import 'bank_payment_entry_screen.dart';

class BeneficiaryDetailScreen extends ConsumerWidget {
  final String beneficiaryId;

  const BeneficiaryDetailScreen({super.key, required this.beneficiaryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final beneficiariesAsync = ref.watch(beneficiariesStreamProvider);
    final paymentsAsync =
        ref.watch(beneficiaryPaymentsStreamProvider(beneficiaryId));

    return beneficiariesAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('बैंक विवरण / Bank Details')),
        body: const Center(
          child: Text('डेटा लोड नहीं हो सका / Failed to load bank details'),
        ),
      ),
      data: (list) {
        final beneficiary =
            list.where((b) => b.id == beneficiaryId).firstOrNull;
        if (beneficiary == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('बैंक विवरण / Bank Details')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('खाता नहीं मिला / Beneficiary not found'),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('वापस जाएं / Go Back'),
                  ),
                ],
              ),
            ),
          );
        }

        final payments =
            paymentsAsync.valueOrNull ?? const <BankPaymentsTableData>[];
        double totalDone = 0;
        double totalPending = 0;
        for (final p in payments) {
          if (p.status == 'done') {
            totalDone += p.amount;
          } else {
            totalPending += p.amount;
          }
        }
        final lastTxn = payments.isEmpty ? null : payments.first;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              beneficiary.nickName,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: 'Edit Details',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddBeneficiaryScreen(beneficiary: beneficiary),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Delete Beneficiary',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: 'खाता हटाएं? / Delete Beneficiary?',
                    message:
                        '${beneficiary.nickName} (${beneficiary.beneficiaryName}) को सूची से हटाएं?',
                  );
                  if (ok && context.mounted) {
                    try {
                      await ref
                          .read(appRepositoryProvider)
                          .deleteBeneficiary(beneficiary.id);
                      if (context.mounted) {
                        showSuccess(context, 'खाता हटाया गया / Deleted');
                        Navigator.pop(context);
                      }
                    } catch (_) {
                      if (context.mounted) {
                        showError(
                            context, 'हटाया नहीं जा सका / Could not delete');
                      }
                    }
                  }
                },
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    BankPaymentEntryScreen(initialBeneficiary: beneficiary),
              ),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('नया भुगतान / Pay'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 88),
            children: [
              // ── ACCOUNT DETAILS CARD ──
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        beneficiary.nickName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        beneficiary.beneficiaryName,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const Divider(height: 20),
                      _CopyableRow(
                        label: 'Account Number',
                        value: beneficiary.accountNumber,
                      ),
                      if (beneficiary.ifscCode != null &&
                          beneficiary.ifscCode!.isNotEmpty)
                        _CopyableRow(
                          label: 'IFSC',
                          value: beneficiary.ifscCode!,
                        ),
                      if (beneficiary.bankName != null &&
                          beneficiary.bankName!.isNotEmpty)
                        _CopyableRow(
                          label: 'Bank',
                          value: beneficiary.bankName!,
                          allowCopy: false,
                        ),
                      if (beneficiary.upiId != null &&
                          beneficiary.upiId!.isNotEmpty)
                        _CopyableRow(
                          label: 'UPI ID',
                          value: beneficiary.upiId!,
                        ),
                      if (beneficiary.phone != null &&
                          beneficiary.phone!.isNotEmpty)
                        _CopyableRow(
                          label: 'Mobile',
                          value: beneficiary.phone!,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // ── LAST TRANSACTION & TOTALS ──
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'कुल भुगतान / Paid',
                      value: formatRupees(totalDone),
                      color: AppTheme.moneyIn,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      label: 'बाकी / Pending',
                      value: formatRupees(totalPending),
                      color: Colors.orange.shade800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (lastTxn != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.history_rounded,
                          color: AppTheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Last Transaction: ${formatRupees(lastTxn.amount)} on ${formatDateYmd(lastTxn.paymentDate)} (${lastTxn.status == 'done' ? 'Done' : 'Pending'})',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              const Text(
                'भुगतान इतिहास / Payment History',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),

              paymentsAsync.when(
                loading: () => const Center(
                    child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                )),
                error: (_, __) => const Text('Could not load payments'),
                data: (txns) {
                  if (txns.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'अभी तक कोई भुगतान नहीं / No payment history yet',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: txns.map((p) {
                      final isDone = p.status == 'done';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BankPaymentEntryScreen(
                                initialBeneficiary: beneficiary,
                                existingPayment: p,
                              ),
                            ),
                          ),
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
                                  : Colors.orange.shade700,
                            ),
                          ),
                          title: Text(
                            formatRupees(p.amount),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            '${formatDateYmd(p.paymentDate)} • ${(p.sourceApp ?? p.paymentChannel).toUpperCase()}'
                            '${p.upiIdUsed != null ? ' (${p.upiIdUsed})' : ''}'
                            '${p.receiverMobile != null ? '\n📱 ${p.receiverMobile}' : ''}'
                            '${p.senderName != null ? '\nFrom: ${p.senderName}' : ''}'
                            '${p.utrReference != null ? '\nUTR: ${p.utrReference}' : ''}',
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!isDone)
                                IconButton(
                                  tooltip: 'Mark Done',
                                  icon: const Icon(Icons.task_alt_rounded,
                                      color: AppTheme.moneyIn),
                                  onPressed: () async {
                                    await ref
                                        .read(appRepositoryProvider)
                                        .markBankPaymentDone(p.id);
                                    if (context.mounted) {
                                      showSuccess(context,
                                          'Done चिह्नित / Marked Done');
                                    }
                                  },
                                ),
                              IconButton(
                                tooltip: 'Share Advice',
                                icon: const Icon(Icons.share_rounded, size: 20),
                                onPressed: () {
                                  final tail = beneficiary
                                              .accountNumber.length >
                                          4
                                      ? beneficiary.accountNumber.substring(
                                          beneficiary.accountNumber.length - 4)
                                      : beneficiary.accountNumber;
                                  final msg =
                                      'Bhola Traders Payment Update:\nBeneficiary: ${beneficiary.nickName} (${beneficiary.beneficiaryName})\nAccount: ••$tail\nAmount: ${formatRupees(p.amount)}\nDate: ${formatDateYmd(p.paymentDate)}\nStatus: ${isDone ? 'PAID' : 'PENDING'}${p.utrReference != null ? '\nUTR: ${p.utrReference}' : ''}';
                                  SharePlus.instance
                                      .share(ShareParams(text: msg));
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CopyableRow extends StatelessWidget {
  final String label;
  final String value;
  final bool allowCopy;

  const _CopyableRow({
    required this.label,
    required this.value,
    this.allowCopy = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (allowCopy)
            IconButton(
              icon: const Icon(Icons.copy_rounded, size: 18),
              tooltip: 'Copy',
              visualDensity: VisualDensity.compact,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                showSuccess(context, '$label copied');
              },
            ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 12, color: color, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
