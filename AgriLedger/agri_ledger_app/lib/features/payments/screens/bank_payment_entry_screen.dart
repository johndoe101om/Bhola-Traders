// lib/features/payments/screens/bank_payment_entry_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../core/widgets/voice_text_field.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';
import '../../../services/upi_share_service.dart';
import 'add_beneficiary_screen.dart';
import 'add_contact_screen.dart';

class BankPaymentEntryScreen extends ConsumerStatefulWidget {
  final BeneficiariesTableData? initialBeneficiary;
  final ContactsTableData? initialContact;
  final BankPaymentsTableData? existingPayment;
  final String? initialReceiverName;
  final String? initialReceiverMobile;
  final String? initialSenderName;
  final double? initialAmount;
  final DateTime? initialDate;
  final String? initialStatus;
  final String? initialChannel;
  final String? initialSourceApp;
  final String? initialUtr;
  final String? initialUpiId;
  final String? initialScreenshotPath;
  final String? initialNotes;

  const BankPaymentEntryScreen({
    super.key,
    this.initialBeneficiary,
    this.initialContact,
    this.existingPayment,
    this.initialReceiverName,
    this.initialReceiverMobile,
    this.initialSenderName,
    this.initialAmount,
    this.initialDate,
    this.initialStatus,
    this.initialChannel,
    this.initialSourceApp,
    this.initialUtr,
    this.initialUpiId,
    this.initialScreenshotPath,
    this.initialNotes,
  });

  @override
  ConsumerState<BankPaymentEntryScreen> createState() =>
      _BankPaymentEntryScreenState();
}

class _BankPaymentEntryScreenState
    extends ConsumerState<BankPaymentEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _receiverNameCtrl = TextEditingController();
  final _receiverMobileCtrl = TextEditingController();
  final _senderNameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _upiIdCtrl = TextEditingController();
  final _utrCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  BeneficiariesTableData? _selectedBeneficiary;
  ContactsTableData? _selectedContact;
  late DateTime _paymentDate;
  String _status = 'pending';
  String _channel = 'upi';
  String _sourceApp = 'Manual';
  bool _saving = false;
  bool _alsoPostPartyCashOut = false;

  bool get _isEdit => widget.existingPayment != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingPayment;
    if (existing != null) {
      _selectedBeneficiary = widget.initialBeneficiary;
      _selectedContact = widget.initialContact;
      _receiverNameCtrl.text = existing.receiverName ??
          widget.initialBeneficiary?.nickName ??
          widget.initialContact?.name ??
          '';
      _receiverMobileCtrl.text = existing.receiverMobile ??
          widget.initialBeneficiary?.phone ??
          widget.initialContact?.phone ??
          '';
      _senderNameCtrl.text = existing.senderName ?? '';
      _amountCtrl.text = existing.amount.toStringAsFixed(
          existing.amount == existing.amount.roundToDouble() ? 0 : 2);
      _paymentDate = DateTime.tryParse(existing.paymentDate) ?? DateTime.now();
      _status = existing.status;
      _channel = existing.paymentChannel;
      _sourceApp = existing.sourceApp ?? 'Manual';
      _upiIdCtrl.text = existing.upiIdUsed ?? '';
      _utrCtrl.text = existing.utrReference ?? '';
      _notesCtrl.text = existing.notes ?? '';
    } else {
      _selectedBeneficiary = widget.initialBeneficiary;
      _selectedContact = widget.initialContact;
      _receiverNameCtrl.text = widget.initialReceiverName ??
          widget.initialBeneficiary?.nickName ??
          widget.initialContact?.name ??
          '';
      _receiverMobileCtrl.text = widget.initialReceiverMobile ??
          widget.initialBeneficiary?.phone ??
          widget.initialContact?.phone ??
          '';
      _senderNameCtrl.text = widget.initialSenderName ?? '';
      _paymentDate = widget.initialDate ?? DateTime.now();
      _status = widget.initialStatus ?? 'pending';
      _channel = widget.initialChannel ?? 'upi';
      _sourceApp = widget.initialSourceApp ?? 'Manual';
      _upiIdCtrl.text = widget.initialUpiId ??
          widget.initialBeneficiary?.upiId ??
          widget.initialContact?.upiId ??
          '';
      if (widget.initialAmount != null && widget.initialAmount! > 0) {
        _amountCtrl.text = widget.initialAmount!.toStringAsFixed(
            widget.initialAmount! == widget.initialAmount!.roundToDouble()
                ? 0
                : 2);
      }
      if (widget.initialUtr != null) _utrCtrl.text = widget.initialUtr!;
      if (widget.initialNotes != null) _notesCtrl.text = widget.initialNotes!;
      if (_senderNameCtrl.text.isEmpty) {
        _loadDefaultSender();
      }
    }
  }

  Future<void> _loadDefaultSender() async {
    final s = await ref.read(upiShareServiceProvider).getDefaultSenderName();
    if (s.isNotEmpty && mounted && _senderNameCtrl.text.isEmpty) {
      _senderNameCtrl.text = s;
    }
  }

  @override
  void dispose() {
    _receiverNameCtrl.dispose();
    _receiverMobileCtrl.dispose();
    _senderNameCtrl.dispose();
    _amountCtrl.dispose();
    _upiIdCtrl.dispose();
    _utrCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && mounted) {
      setState(() => _paymentDate = picked);
    }
  }

  Future<void> _pickReceiver(
    List<BeneficiariesTableData> beneficiaries,
    List<ContactsTableData> contacts,
  ) async {
    final res = await showModalBottomSheet<_ReceiverPickResult>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _UnifiedReceiverPickerSheet(
        beneficiaries: beneficiaries,
        contacts: contacts,
      ),
    );
    if (res == null || !mounted) return;
    setState(() {
      _selectedBeneficiary = res.beneficiary;
      _selectedContact = res.contact;
      if (res.beneficiary != null) {
        _receiverNameCtrl.text = res.beneficiary!.nickName;
        if (res.beneficiary!.phone != null &&
            res.beneficiary!.phone!.isNotEmpty) {
          _receiverMobileCtrl.text = res.beneficiary!.phone!;
        }
        if (res.beneficiary!.upiId != null &&
            res.beneficiary!.upiId!.isNotEmpty) {
          _upiIdCtrl.text = res.beneficiary!.upiId!;
        }
      } else if (res.contact != null) {
        _receiverNameCtrl.text = res.contact!.name;
        _receiverMobileCtrl.text = res.contact!.phone;
        if (res.contact!.upiId != null && res.contact!.upiId!.isNotEmpty) {
          _upiIdCtrl.text = res.contact!.upiId!;
        }
      }
    });
  }

  Future<void> _save() async {
    final receiverName = _receiverNameCtrl.text.trim();
    if (_selectedBeneficiary == null &&
        _selectedContact == null &&
        receiverName.isEmpty) {
      showError(
          context, 'लाभार्थी चुनें या नाम डालें / Select or enter receiver');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (amount <= 0) {
      showError(context, 'सही राशि डालें / Enter valid amount > 0');
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(appRepositoryProvider);
      final utr = _utrCtrl.text.trim().isEmpty ? null : _utrCtrl.text.trim();
      final upiUsed =
          _upiIdCtrl.text.trim().isEmpty ? null : _upiIdCtrl.text.trim();
      final notes =
          _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim();
      final rMobile = _receiverMobileCtrl.text.trim().isEmpty
          ? null
          : _receiverMobileCtrl.text.trim();
      final sender = _senderNameCtrl.text.trim().isEmpty
          ? null
          : _senderNameCtrl.text.trim();

      if (_isEdit) {
        await repo.updateBankPayment(
          widget.existingPayment!.id,
          beneficiaryId: _selectedBeneficiary?.id,
          contactId: _selectedContact?.id,
          receiverName: receiverName,
          receiverMobile: rMobile,
          senderName: sender,
          amount: amount,
          paymentDate: _paymentDate,
          paymentTime: widget.existingPayment!.paymentTime,
          status: _status,
          paymentChannel: _channel,
          sourceApp: _sourceApp,
          utrReference: utr,
          upiIdUsed: upiUsed,
          screenshotPath: widget.initialScreenshotPath ??
              widget.existingPayment!.screenshotPath,
          notes: notes,
        );
        if (mounted) {
          showSuccess(context, 'भुगतान अपडेट हुआ / Payment updated');
          Navigator.pop(context, true);
        }
      } else {
        if (utr != null) {
          final dup = await repo.getBankPaymentByUtr(utr);
          if (dup != null && mounted) {
            showError(
              context,
              'यह UTR ($utr) पहले से दर्ज है / Duplicate UTR already recorded',
            );
            setState(() => _saving = false);
            return;
          }
        }

        await repo.createBankPayment(
          beneficiaryId: _selectedBeneficiary?.id,
          contactId: _selectedContact?.id,
          receiverName: receiverName,
          receiverMobile: rMobile,
          senderName: sender,
          amount: amount,
          paymentDate: _paymentDate,
          paymentTime: DateFormat('HH:mm:ss').format(DateTime.now()),
          status: _status,
          paymentChannel: _channel,
          sourceApp: _sourceApp,
          utrReference: utr,
          upiIdUsed: upiUsed,
          screenshotPath: widget.initialScreenshotPath,
          notes: notes,
        );

        if (_alsoPostPartyCashOut &&
            _status == 'done' &&
            _selectedBeneficiary?.linkedPartyId != null) {
          await repo.createTransaction(
            partyId: _selectedBeneficiary!.linkedPartyId!,
            txnType: 'cash_out',
            amount: amount,
            paymentMode: _channel == 'cash' ? 'cash' : 'upi',
            entryDate: _paymentDate,
            notes:
                'Bank/UPI Pay (${_selectedBeneficiary!.nickName})${utr != null ? ' • UTR $utr' : ''}',
          );
        }

        if (mounted) {
          showSuccess(
            context,
            _status == 'done'
                ? 'भुगतान सेव हुआ (Done) / Payment saved'
                : 'पेंडिंग में सेव हुआ / Saved as Pending',
          );
          Navigator.pop(context, true);
        }
      }
    } catch (_) {
      if (mounted) {
        showError(context, 'भुगतान सेव नहीं हो सका / Failed to save payment');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final beneficiaries =
        ref.watch(beneficiariesStreamProvider).valueOrNull ?? const [];
    final contacts = ref.watch(contactsStreamProvider).valueOrNull ?? const [];
    final summary = ref.watch(bankPaymentSummaryProvider);

    if (_selectedBeneficiary == null &&
        _isEdit &&
        widget.existingPayment!.beneficiaryId != null) {
      _selectedBeneficiary = beneficiaries
          .where((b) => b.id == widget.existingPayment!.beneficiaryId)
          .firstOrNull;
    }
    if (_selectedContact == null &&
        _isEdit &&
        widget.existingPayment!.contactId != null) {
      _selectedContact = contacts
          .where((c) => c.id == widget.existingPayment!.contactId)
          .firstOrNull;
    }

    final BankPaymentsTableData? lastTxn = _selectedBeneficiary != null
        ? summary.lastPaymentByBeneficiary[_selectedBeneficiary!.id]
        : (_selectedContact != null
            ? summary.lastPaymentByContact[_selectedContact!.id]
            : null);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit
            ? 'भुगतान बदलें / Edit Payment'
            : 'नया बैंक भुगतान / New Bank Payment'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── RECEIVER PICKER CARD (BANK BENEFICIARIES + CONTACTS) ──
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _pickReceiver(beneficiaries, contacts),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: (_selectedBeneficiary == null &&
                            _selectedContact == null)
                        ? AppTheme.primary
                        : AppTheme.divider,
                    width: 1.4,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                      child: Icon(
                        _selectedBeneficiary != null
                            ? Icons.account_balance_rounded
                            : Icons.contacts_rounded,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: (_selectedBeneficiary == null &&
                              _selectedContact == null)
                          ? Text(
                              'बैंक खाता या संपर्क चुनें (${beneficiaries.length} + ${contacts.length}) / Select Receiver',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedBeneficiary?.nickName ??
                                      _selectedContact!.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  _selectedBeneficiary != null
                                      ? '${_selectedBeneficiary!.beneficiaryName} • A/c ${_maskAcc(_selectedBeneficiary!.accountNumber)}'
                                      : 'Contact • ${_selectedContact!.phone}',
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
                    const Icon(Icons.search_rounded, color: AppTheme.primary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () async {
                    final newId = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddBeneficiaryScreen(),
                      ),
                    );
                    if (newId != null && mounted) {
                      final fresh = await ref
                          .read(appRepositoryProvider)
                          .getBeneficiaryById(newId);
                      if (fresh != null && mounted) {
                        setState(() {
                          _selectedBeneficiary = fresh;
                          _receiverNameCtrl.text = fresh.nickName;
                          if (fresh.phone != null) {
                            _receiverMobileCtrl.text = fresh.phone!;
                          }
                        });
                      }
                    }
                  },
                  icon: const Icon(Icons.account_balance_rounded, size: 17),
                  label: const Text('+ Add Bank'),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final newId = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddContactScreen(),
                      ),
                    );
                    if (newId != null && mounted) {
                      final fresh = await ref
                          .read(appRepositoryProvider)
                          .getContactById(newId);
                      if (fresh != null && mounted) {
                        setState(() {
                          _selectedContact = fresh;
                          _receiverNameCtrl.text = fresh.name;
                          _receiverMobileCtrl.text = fresh.phone;
                        });
                      }
                    }
                  },
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
                  label: const Text('+ Add Contact'),
                ),
              ],
            ),

            // ── INLINE LAST TRANSACTION CARD ──
            if (_selectedBeneficiary != null || _selectedContact != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: lastTxn == null
                      ? Colors.grey.shade100
                      : AppTheme.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: lastTxn == null
                        ? Colors.grey.shade300
                        : AppTheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      lastTxn == null
                          ? Icons.history_toggle_off_rounded
                          : Icons.history_rounded,
                      color: lastTxn == null
                          ? AppTheme.textSecondary
                          : AppTheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: lastTxn == null
                          ? const Text(
                              'पिछला भुगतान: कोई पिछला लेन-देन नहीं / Last Transaction: None yet',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'पिछला भुगतान / Last Transaction: ${formatRupees(lastTxn.amount)}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${formatDateYmd(lastTxn.paymentDate)} • ${lastTxn.status == 'done' ? 'Done ✓' : 'Pending ⏳'}${lastTxn.utrReference != null ? ' • UTR ${lastTxn.utrReference}' : ''}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ],

            // ── AMOUNT ──
            TextFormField(
              controller: _amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(
                labelText: 'राशि (₹) / Amount *',
                prefixIcon: Icon(Icons.currency_rupee_rounded),
              ),
              validator: (v) {
                final val = double.tryParse(v?.trim() ?? '');
                if (val == null || val <= 0) {
                  return 'सही राशि डालें / Enter valid amount > 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            // ── RECEIVER NAME & MOBILE NUMBER ──
            TextFormField(
              controller: _receiverNameCtrl,
              decoration: const InputDecoration(
                labelText: 'प्राप्तकर्ता नाम / Receiver Name *',
                prefixIcon: Icon(Icons.person_rounded),
              ),
              validator: (v) {
                if ((v?.trim().isEmpty ?? true) &&
                    _selectedBeneficiary == null &&
                    _selectedContact == null) {
                  return 'प्राप्तकर्ता का नाम डालें / Enter receiver name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _receiverMobileCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'मोबाइल नं. / Receiver Mobile',
                      prefixIcon: Icon(Icons.phone_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _senderNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'भेजने वाला / Sender Name',
                      prefixIcon: Icon(Icons.account_circle_outlined),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── STATUS TOGGLE (PENDING VS DONE) ──
            const Text(
              'स्थिति / Status *',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('⏳ बाकी / Pending')),
                    selected: _status == 'pending',
                    selectedColor: Colors.orange.shade100,
                    onSelected: (_) => setState(() => _status = 'pending'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('✅ पूरा / Done')),
                    selected: _status == 'done',
                    selectedColor: Colors.green.shade100,
                    onSelected: (_) => setState(() => _status = 'done'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'तारीख / Date',
                        prefixIcon: Icon(Icons.calendar_today_rounded),
                      ),
                      child: Text(
                        DateFormat('dd MMM yyyy').format(_paymentDate),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue:
                        AppConstants.bankPaymentChannels.contains(_channel)
                            ? _channel
                            : 'upi',
                    decoration: const InputDecoration(
                      labelText: 'माध्यम / Channel',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    items: AppConstants.bankPaymentChannels
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              AppConstants.bankPaymentChannelLabels[c] ?? c,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _channel = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: const [
                      'Manual',
                      'PhonePe',
                      'Google Pay',
                      'Paytm',
                      'BHIM',
                      'UPI',
                    ].contains(_sourceApp)
                        ? _sourceApp
                        : 'Manual',
                    decoration: const InputDecoration(
                      labelText: 'UPI App / Source',
                      prefixIcon: Icon(Icons.apps_rounded),
                    ),
                    items: const [
                      'Manual',
                      'PhonePe',
                      'Google Pay',
                      'Paytm',
                      'BHIM',
                      'UPI',
                    ]
                        .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _sourceApp = v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _upiIdCtrl,
                    decoration: const InputDecoration(
                      labelText: 'UPI ID Used',
                      hintText: '98xx@ybl',
                      prefixIcon: Icon(Icons.alternate_email_rounded),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _utrCtrl,
              decoration: const InputDecoration(
                labelText: 'UTR / Transaction ID (Optional)',
                hintText: 'e.g. 670756281253',
                prefixIcon: Icon(Icons.receipt_long_rounded),
              ),
              validator: (v) {
                if ((v?.trim().length ?? 0) > 100) return 'Max 100 chars';
                return null;
              },
            ),
            const SizedBox(height: 14),

            VoiceTextFormField(
              controller: _notesCtrl,
              labelText: 'नोट्स / Notes',
              prefixIcon: const Icon(Icons.notes_rounded),
              maxLines: 2,
            ),

            if (!_isEdit &&
                _status == 'done' &&
                _selectedBeneficiary?.linkedPartyId != null) ...[
              const SizedBox(height: 10),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _alsoPostPartyCashOut,
                onChanged: (v) =>
                    setState(() => _alsoPostPartyCashOut = v ?? false),
                title: const Text(
                  'पार्टी खाते में भी लिखें / Also add Cash-Out to linked Party Khata',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ],

            const SizedBox(height: 22),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(_isEdit
                    ? 'अपडेट करें / Update Payment'
                    : 'सेव करें / Save Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _maskAcc(String acc) {
    if (acc.length <= 4) return acc;
    return '••${acc.substring(acc.length - 4)}';
  }
}

class _ReceiverPickResult {
  final BeneficiariesTableData? beneficiary;
  final ContactsTableData? contact;

  const _ReceiverPickResult({this.beneficiary, this.contact});
}

class _UnifiedReceiverPickerSheet extends StatefulWidget {
  final List<BeneficiariesTableData> beneficiaries;
  final List<ContactsTableData> contacts;

  const _UnifiedReceiverPickerSheet({
    required this.beneficiaries,
    required this.contacts,
  });

  @override
  State<_UnifiedReceiverPickerSheet> createState() =>
      _UnifiedReceiverPickerSheetState();
}

class _UnifiedReceiverPickerSheetState
    extends State<_UnifiedReceiverPickerSheet> {
  String _query = '';
  bool _showContacts = false;

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filteredBens = q.isEmpty
        ? widget.beneficiaries
        : widget.beneficiaries.where((b) {
            return b.beneficiaryName.toLowerCase().contains(q) ||
                b.nickName.toLowerCase().contains(q) ||
                b.accountNumber.toLowerCase().contains(q) ||
                (b.phone?.toLowerCase().contains(q) ?? false);
          }).toList();

    final filteredContacts = q.isEmpty
        ? widget.contacts
        : widget.contacts.where((c) {
            return c.name.toLowerCase().contains(q) ||
                c.phone.toLowerCase().contains(q) ||
                (c.altPhone?.toLowerCase().contains(q) ?? false);
          }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, scrollCtrl) => Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText:
                    'नाम, मोबाइल या खाता खोजें / Search Bank or Contact...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    selected: !_showContacts,
                    label: Center(child: Text('बैंक (${filteredBens.length})')),
                    onSelected: (_) => setState(() => _showContacts = false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    selected: _showContacts,
                    label: Center(
                        child: Text('संपर्क (${filteredContacts.length})')),
                    onSelected: (_) => setState(() => _showContacts = true),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _showContacts
                ? (filteredContacts.isEmpty
                    ? const Center(child: Text('कोई संपर्क नहीं मिला'))
                    : ListView.separated(
                        controller: scrollCtrl,
                        itemCount: filteredContacts.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, idx) {
                          final c = filteredContacts[idx];
                          return ListTile(
                            leading: const Icon(Icons.phone_rounded),
                            title: Text(c.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text(
                              '${c.phone}${c.organization != null ? ' • ${c.organization}' : ''}',
                            ),
                            onTap: () => Navigator.pop(
                                ctx, _ReceiverPickResult(contact: c)),
                          );
                        },
                      ))
                : (filteredBens.isEmpty
                    ? const Center(child: Text('कोई बैंक खाता नहीं मिला'))
                    : ListView.separated(
                        controller: scrollCtrl,
                        itemCount: filteredBens.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, idx) {
                          final b = filteredBens[idx];
                          final tail = b.accountNumber.length > 4
                              ? b.accountNumber
                                  .substring(b.accountNumber.length - 4)
                              : b.accountNumber;
                          return ListTile(
                            leading: const Icon(Icons.account_balance_rounded),
                            title: Text(b.nickName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text(
                              '${b.beneficiaryName} • A/c ••$tail${b.phone != null ? ' • ${b.phone}' : ''}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: () => Navigator.pop(
                                ctx, _ReceiverPickResult(beneficiary: b)),
                          );
                        },
                      )),
          ),
        ],
      ),
    );
  }
}
