// lib/features/home/widgets/sync_banner.dart
// ─────────────────────────────────────────────────────────────────────
// Shows sync status banner when there are pending offline items or sync errors

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/repositories/providers.dart';

class SyncBanner extends ConsumerWidget {
  const SyncBanner({super.key});

  Future<void> _triggerSync(BuildContext context, WidgetRef ref) async {
    final engine = ref.read(syncEngineProvider);
    final result = await engine.syncNow(force: true);
    if (!context.mounted) return;
    if (result.success) {
      ref.invalidate(todaySummaryProvider);
      ref.invalidate(todayWorkforceStatsProvider);
      ref.invalidate(totalOutstandingBagsProvider);
      if (result.pushed > 0 || result.pulled > 0) {
        showSuccess(
          context,
          'सिंक पूरा! ${result.pushed} अपलोड • ${result.pulled} अपडेट',
        );
      } else {
        showSuccess(context, 'सभी डेटा सिंक है ✓ / All data synced');
      }
    } else {
      showError(
        context,
        result.message ?? 'Sync failed — कृपया बाद में पुनः प्रयास करें',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(syncEngineProvider);
    final state = engine.state;
    final pendingCount =
        ref.watch(syncCountProvider).valueOrNull ?? state.pendingCount;

    if (pendingCount == 0 && state.status != SyncStatus.failed) {
      return const SizedBox.shrink();
    }

    Color bgColor;
    Color iconColor;
    IconData icon;
    String message;
    String? subtitle;

    switch (state.status) {
      case SyncStatus.syncing:
        bgColor = Colors.blue[50]!;
        iconColor = Colors.blue[700]!;
        icon = Icons.sync_rounded;
        message = 'सिंक हो रहा है... / Syncing...';
      case SyncStatus.failed:
        bgColor = Colors.red[50]!;
        iconColor = Colors.red[700]!;
        icon = Icons.sync_problem_rounded;
        message = pendingCount > 0
            ? '$pendingCount एंट्री sync नहीं हुई / $pendingCount pending'
            : 'सिंक विफल / Sync failed';
        subtitle = state.lastError;
      case SyncStatus.offline:
        bgColor = Colors.orange[50]!;
        iconColor = Colors.orange[700]!;
        icon = Icons.cloud_off_rounded;
        message = 'ऑफ़लाइन • $pendingCount एंट्री लोकल सेव है';
      default:
        bgColor = Colors.orange[50]!;
        iconColor = Colors.orange[800]!;
        icon = Icons.cloud_upload_rounded;
        message =
            '$pendingCount एंट्री sync बाकी है / $pendingCount pending sync';
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          state.status == SyncStatus.syncing
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: iconColor))
              : Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    color: iconColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: iconColor.withValues(alpha: 0.85),
                        fontSize: 11.5,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          TextButton(
            onPressed: state.isBusy ? null : () => _triggerSync(context, ref),
            child: Text(
              state.isBusy ? '...' : 'Sync Now',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
