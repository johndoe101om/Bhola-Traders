// lib/features/payments/screens/contact_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';
import 'add_contact_screen.dart';
import 'bank_payment_entry_screen.dart';

class ContactDetailScreen extends ConsumerWidget {
  final String contactId;

  const ContactDetailScreen({super.key, required this.contactId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsStreamProvider);
    final paymentsAsync = ref.watch(contactPaymentsStreamProvider(contactId));

    return contactsAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('संपर्क विवरण / Contact Details')),
        body: const Center(
          child: Text('डेटा लोड नहीं हो सका / Failed to load contact'),
        ),
      ),
      data: (list) {
        final contact = list.where((c) => c.id == contactId).firstOrNull;
        if (contact == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('संपर्क विवरण / Contact Details')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('संपर्क नहीं मिला / Contact not found'),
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
            title: Text(contact.name, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: 'Call',
                icon: const Icon(Icons.call_rounded),
                onPressed: () {
                  launchUrl(Uri(scheme: 'tel', path: contact.phone));
                },
              ),
              IconButton(
                tooltip: 'Edit Contact',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddContactScreen(contact: contact),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Delete Contact',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: 'संपर्क हटाएं? / Delete Contact?',
                    message: '${contact.name} (${contact.phone}) को हटाएं?',
                  );
                  if (ok && context.mounted) {
                    await ref
                        .read(appRepositoryProvider)
                        .deleteContact(contact.id);
                    if (context.mounted) {
                      showSuccess(context, 'संपर्क हटाया गया / Deleted');
                      Navigator.pop(context);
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
                builder: (_) => BankPaymentEntryScreen(initialContact: contact),
              ),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('नया भुगतान / Pay'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 88),
            children: [
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (contact.organization != null &&
                          contact.organization!.isNotEmpty)
                        Text(
                          contact.organization!,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      const Divider(height: 18),
                      _ContactCopyRow(label: 'Mobile', value: contact.phone),
                      if (contact.altPhone != null &&
                          contact.altPhone!.isNotEmpty)
                        _ContactCopyRow(
                            label: 'Alt Phone', value: contact.altPhone!),
                      if (contact.upiId != null && contact.upiId!.isNotEmpty)
                        _ContactCopyRow(label: 'UPI ID', value: contact.upiId!),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _ContactStatTile(
                      label: 'कुल भुगतान / Paid',
                      value: formatRupees(totalDone),
                      color: AppTheme.moneyIn,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ContactStatTile(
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
                  ),
                ),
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
                                initialContact: contact,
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
                            '${p.senderName != null ? '\nFrom: ${p.senderName}' : ''}'
                            '${p.utrReference != null ? '\nUTR: ${p.utrReference}' : ''}',
                            maxLines: 4,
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
                                tooltip: 'Share Receipt Summary',
                                icon: const Icon(Icons.share_rounded, size: 20),
                                onPressed: () {
                                  final msg =
                                      'Bhola Traders Payment Update:\nReceiver: ${p.receiverName ?? contact.name}\nMobile: ${p.receiverMobile ?? contact.phone}\nAmount: ${formatRupees(p.amount)}${p.senderName != null ? '\nSender: ${p.senderName}' : ''}\nVia: ${(p.sourceApp ?? p.paymentChannel).toUpperCase()}${p.utrReference != null ? '\nUTR: ${p.utrReference}' : ''}\nDate: ${formatDateYmd(p.paymentDate)}\nStatus: ${isDone ? 'PAID' : 'PENDING'}';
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

class _ContactCopyRow extends StatelessWidget {
  final String label;
  final String value;

  const _ContactCopyRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 96,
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

class _ContactStatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ContactStatTile({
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
          Text(
            label,
            style: TextStyle(
                fontSize: 12, color: color, fontWeight: FontWeight.w600),
          ),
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
