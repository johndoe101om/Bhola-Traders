// lib/features/payments/widgets/bank_payments_dashboard_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/repositories/providers.dart';

class BankPaymentsDashboardCard extends ConsumerWidget {
  final VoidCallback onOpenPayments;

  const BankPaymentsDashboardCard({super.key, required this.onOpenPayments});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(bankPaymentSummaryProvider);
    final benCount =
        ref.watch(beneficiariesStreamProvider).valueOrNull?.length ?? 0;
    final contactCount =
        ref.watch(contactsStreamProvider).valueOrNull?.length ?? 0;

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      child: InkWell(
        onTap: onOpenPayments,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.account_balance_rounded,
                      color: AppTheme.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'बैंक भुगतान / Bank Payments',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '$benCount बैंक खाता • $contactCount संपर्क',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MiniDaySummary(
                      dayLabel: 'आज / Today',
                      doneCount: summary.todayDoneCount,
                      pendingCount: summary.todayPendingCount,
                      doneAmount: summary.todayDoneAmount,
                      pendingAmount: summary.todayPendingAmount,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniDaySummary(
                      dayLabel: 'कल / Yesterday',
                      doneCount: summary.yesterdayDoneCount,
                      pendingCount: summary.yesterdayPendingCount,
                      doneAmount: summary.yesterdayDoneAmount,
                      pendingAmount: summary.yesterdayPendingAmount,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniDaySummary extends StatelessWidget {
  final String dayLabel;
  final int doneCount;
  final int pendingCount;
  final double doneAmount;
  final double pendingAmount;

  const _MiniDaySummary({
    required this.dayLabel,
    required this.doneCount,
    required this.pendingCount,
    required this.doneAmount,
    required this.pendingAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dayLabel,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '✅ $doneCount Done (${formatRupees(doneAmount)})',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.moneyIn,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '⏳ $pendingCount Pending (${formatRupees(pendingAmount)})',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.orange.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
