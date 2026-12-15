// lib/features/home/widgets/recent_txn_tile.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/local/local_database.dart';

class RecentTxnTile extends StatelessWidget {
  final TransactionsTableData txn;
  const RecentTxnTile({super.key, required this.txn});

  @override
  Widget build(BuildContext context) {
    final color = txnColor(txn.txnType);
    final isIn = txn.direction == 'in';
    final label = AppConstants.txnTypeLabels[txn.txnType]?.split('\n').last ??
        txn.txnType;
    final emoji = commodityEmoji(txn.commodity);
    final dateStr =
        formatDate(DateTime.tryParse(txn.entryDate) ?? DateTime.now());
    final createdAt = tryParseDateTime(txn.createdAt);
    final timeStr = createdAt != null ? formatTime(createdAt.toLocal()) : '';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                txn.partyId, // Will be replaced with party name via join
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${isIn ? '+' : '-'}${formatRupees(txn.amount)}',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12, color: color, fontWeight: FontWeight.w600)),
            ),
            if (txn.commodity != null) ...[
              const SizedBox(width: 6),
              Text(txn.commodity!,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary)),
            ],
            if (txn.quantityKg != null) ...[
              const SizedBox(width: 4),
              Text(formatKg(txn.quantityKg!),
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary)),
            ],
            const Spacer(),
            Text('$dateStr${timeStr.isNotEmpty ? ', $timeStr' : ''}',
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
            if (txn.syncedAt == null)
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: Icon(Icons.cloud_off_rounded,
                    size: 14, color: AppTheme.textHint),
              ),
          ],
        ),
      ),
    );
  }
}
