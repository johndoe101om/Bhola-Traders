// lib/features/employees/widgets/employee_exit_dialogs.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../core/widgets/voice_text_field.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';

const _quickLeaveReasons = [
  'स्वयं छोड़ा / Quit',
  'गाँव गए / Went Home',
  'दूसरी जगह / Other Job',
  'निकाला गया / Terminated',
];

Future<bool> showMarkEmployeeLeftDialog(
  BuildContext context,
  WidgetRef ref,
  EmployeesTableData employee,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _MarkEmployeeLeftDialog(employee: employee),
  );

  if (result == true && context.mounted) {
    showSuccess(
      context,
      '${employee.name} को "काम छोड़ा" में भेजा गया / Marked as Left',
    );
    return true;
  }
  return false;
}

Future<bool> showRejoinEmployeeDialog(
  BuildContext context,
  WidgetRef ref,
  EmployeesTableData employee,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => _RejoinEmployeeDialog(employee: employee),
  );

  if (result == true && context.mounted) {
    showSuccess(
      context,
      '${employee.name} वापस सक्रिय हो गए / Rejoined active staff',
    );
    return true;
  }
  return false;
}

class _MarkEmployeeLeftDialog extends ConsumerStatefulWidget {
  final EmployeesTableData employee;

  const _MarkEmployeeLeftDialog({required this.employee});

  @override
  ConsumerState<_MarkEmployeeLeftDialog> createState() =>
      _MarkEmployeeLeftDialogState();
}

class _MarkEmployeeLeftDialogState
    extends ConsumerState<_MarkEmployeeLeftDialog> {
  final _reasonCtrl = TextEditingController();
  DateTime _leftDate = DateTime.now();
  String? _selectedQuickReason;
  bool _saving = false;
  late final Future<Map<String, dynamic>> _ledgerFuture;

  @override
  void initState() {
    super.initState();
    _ledgerFuture =
        ref.read(appRepositoryProvider).getEmployeeLedger(widget.employee.id);
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await ref.read(appRepositoryProvider).markEmployeeLeft(
            widget.employee.id,
            leftDate: _leftDate,
            leaveReason: _reasonCtrl.text.trim(),
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('[MarkLeftDialog] Error: $e');
      if (mounted) {
        setState(() => _saving = false);
        showError(context, 'अपडेट नहीं हो सका / Could not mark left');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      scrollable: true,
      title: Row(
        children: [
          Icon(Icons.person_off_rounded, color: Colors.orange.shade800),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'काम छोड़ा / Left Job',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.employee.name} को काम छोड़ा चिह्नित करें?\nMark ${widget.employee.name} as left the job?',
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 10),
            FutureBuilder<Map<String, dynamic>>(
              future: _ledgerFuture,
              builder: (_, snap) => _buildBalanceNotice(snap),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _leftDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (picked != null && mounted) {
                  setState(() => _leftDate = picked);
                }
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_busy_rounded,
                        color: AppTheme.primary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'छोड़ने की तारीख / Left Date',
                            style: TextStyle(
                                fontSize: 11, color: AppTheme.textSecondary),
                          ),
                          Text(
                            formatDate(_leftDate),
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'कारण चुनें (वैकल्पिक) / Reason (Optional)',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _quickLeaveReasons.map((r) {
                final selected = _selectedQuickReason == r;
                return ChoiceChip(
                  label: Text(r, style: const TextStyle(fontSize: 11.5)),
                  selected: selected,
                  selectedColor: Colors.orange.shade100,
                  onSelected: (on) {
                    setState(() {
                      _selectedQuickReason = on ? r : null;
                      if (on) {
                        _reasonCtrl.text = r;
                      } else if (_reasonCtrl.text == r) {
                        _reasonCtrl.clear();
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            VoiceTextFormField(
              controller: _reasonCtrl,
              labelText: 'विवरण / Leave Reason',
              hintText: 'जैसे: गाँव चले गए, काम छोड़ दिया...',
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('रद्द करें / Cancel'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange.shade800,
            foregroundColor: Colors.white,
          ),
          icon: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : const Icon(Icons.person_off_rounded, size: 18),
          label: const Text('चिह्नित करें / Mark Left'),
          onPressed: _saving ? null : _submit,
        ),
      ],
    );
  }

  Widget _buildBalanceNotice(AsyncSnapshot<Map<String, dynamic>> snap) {
    if (!snap.hasData) return const SizedBox.shrink();
    final balance = (snap.data!['balance'] as num?)?.toDouble() ?? 0.0;
    if (balance == 0) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: const Text(
          'हिसाब बराबर है / Balance settled (₹0)',
          style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.moneyIn),
        ),
      );
    }
    final weOwe = balance > 0;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: weOwe ? Colors.orange.shade50 : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: weOwe ? Colors.orange.shade300 : Colors.blue.shade200,
        ),
      ),
      child: Text(
        weOwe
            ? '⚠️ बकाया देना है / Balance Due: ${formatRupees(balance)}\n(काम छोड़ा करने के बाद भी हिसाब चुकता कर सकते हैं)'
            : '⚠️ एडवांस लेना बाकी / Advance Due: ${formatRupees(balance.abs())}',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: weOwe ? Colors.orange.shade900 : Colors.blue.shade900,
        ),
      ),
    );
  }
}

class _RejoinEmployeeDialog extends ConsumerStatefulWidget {
  final EmployeesTableData employee;

  const _RejoinEmployeeDialog({required this.employee});

  @override
  ConsumerState<_RejoinEmployeeDialog> createState() =>
      _RejoinEmployeeDialogState();
}

class _RejoinEmployeeDialogState extends ConsumerState<_RejoinEmployeeDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _wageCtrl;
  late final TextEditingController _notesCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _wageCtrl = TextEditingController(
      text: widget.employee.dailyWageRate > 0
          ? widget.employee.dailyWageRate.toStringAsFixed(0)
          : '',
    );
    _notesCtrl = TextEditingController(text: widget.employee.notes ?? '');
  }

  @override
  void dispose() {
    _wageCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final rate = double.tryParse(_wageCtrl.text.trim());
      await ref.read(appRepositoryProvider).rejoinEmployee(
            widget.employee.id,
            dailyWageRate: rate,
            notes: _notesCtrl.text.trim(),
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('[RejoinDialog] Error: $e');
      if (mounted) {
        setState(() => _saving = false);
        showError(context, 'वापस जोड़ने में त्रुटि / Could not rejoin staff');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      scrollable: true,
      title: const Row(
        children: [
          Icon(Icons.person_add_alt_1_rounded, color: AppTheme.moneyIn),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'वापस काम पर जोड़ें / Rejoin',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.employee.name} को वापस सक्रिय स्टाफ में जोड़ें?\nReactivate ${widget.employee.name} as active staff?',
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 12),
              VoiceTextFormField(
                controller: _wageCtrl,
                keyboardType: TextInputType.number,
                isNumeric: true,
                labelText: 'दैनिक वेतन (₹) / Daily Wage Rate *',
                prefixIcon: const Icon(Icons.currency_rupee_rounded),
                validator: (v) {
                  final parsed = double.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'सही वेतन दर्ज करें / Enter valid rate';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              VoiceTextFormField(
                controller: _notesCtrl,
                labelText: 'टिप्पणी / Notes (Optional)',
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('रद्द करें / Cancel'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.moneyIn,
            foregroundColor: Colors.white,
          ),
          icon: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                )
              : const Icon(Icons.check_circle_outline_rounded, size: 18),
          label: const Text('वापस जोड़ें / Rejoin'),
          onPressed: _saving ? null : _submit,
        ),
      ],
    );
  }
}
