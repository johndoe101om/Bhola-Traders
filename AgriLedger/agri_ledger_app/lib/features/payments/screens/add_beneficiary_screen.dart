// lib/features/payments/screens/add_beneficiary_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_utils.dart';
import '../../../core/widgets/voice_text_field.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';

class AddBeneficiaryScreen extends ConsumerStatefulWidget {
  final BeneficiariesTableData? beneficiary;
  final String? initialName;
  final String? initialUpiId;
  final String? initialIfsc;

  const AddBeneficiaryScreen({
    super.key,
    this.beneficiary,
    this.initialName,
    this.initialUpiId,
    this.initialIfsc,
  });

  @override
  ConsumerState<AddBeneficiaryScreen> createState() =>
      _AddBeneficiaryScreenState();
}

class _AddBeneficiaryScreenState extends ConsumerState<AddBeneficiaryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _nickCtrl = TextEditingController();
  final _accountCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  final _bankCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _linkedPartyId;
  bool _saving = false;

  bool get _isEdit => widget.beneficiary != null;

  @override
  void initState() {
    super.initState();
    final b = widget.beneficiary;
    if (b != null) {
      _nameCtrl.text = b.beneficiaryName;
      _nickCtrl.text = b.nickName;
      _accountCtrl.text = b.accountNumber;
      _ifscCtrl.text = b.ifscCode ?? '';
      _bankCtrl.text = b.bankName ?? '';
      _upiCtrl.text = b.upiId ?? '';
      _phoneCtrl.text = b.phone ?? '';
      _notesCtrl.text = b.notes ?? '';
      _linkedPartyId = b.linkedPartyId;
    } else {
      if (widget.initialName != null) {
        _nameCtrl.text = widget.initialName!;
        _nickCtrl.text = widget.initialName!;
      }
      if (widget.initialUpiId != null) {
        _upiCtrl.text = widget.initialUpiId!;
      }
      if (widget.initialIfsc != null) {
        _ifscCtrl.text = widget.initialIfsc!;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nickCtrl.dispose();
    _accountCtrl.dispose();
    _ifscCtrl.dispose();
    _bankCtrl.dispose();
    _upiCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final repo = ref.read(appRepositoryProvider);
      final name = _nameCtrl.text.trim();
      final nick = _nickCtrl.text.trim().isEmpty ? name : _nickCtrl.text.trim();
      final acc = _accountCtrl.text.trim();
      final ifsc = _ifscCtrl.text.trim().isEmpty
          ? null
          : _ifscCtrl.text.trim().toUpperCase();
      final bank = _bankCtrl.text.trim().isEmpty ? null : _bankCtrl.text.trim();
      final upi = _upiCtrl.text.trim().isEmpty ? null : _upiCtrl.text.trim();
      final phone =
          _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim();
      final notes =
          _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim();

      if (_isEdit) {
        await repo.updateBeneficiary(
          widget.beneficiary!.id,
          beneficiaryName: name,
          nickName: nick,
          accountNumber: acc,
          ifscCode: ifsc,
          bankName: bank,
          upiId: upi,
          phone: phone,
          linkedPartyId: _linkedPartyId,
          notes: notes,
        );
        if (mounted) {
          showSuccess(context, 'खाता विवरण अपडेट हुआ / Bank details updated');
          Navigator.pop(context, widget.beneficiary!.id);
        }
      } else {
        final existing = await repo.getBeneficiaryByAccountNumber(acc);
        if (existing != null && mounted) {
          showError(
            context,
            'यह खाता नं. पहले से मौजूद है (${existing.nickName}) / Account already exists',
          );
          setState(() => _saving = false);
          return;
        }

        final createdId = await repo.createBeneficiary(
          beneficiaryName: name,
          nickName: nick,
          accountNumber: acc,
          ifscCode: ifsc,
          bankName: bank,
          upiId: upi,
          phone: phone,
          linkedPartyId: _linkedPartyId,
          notes: notes,
        );
        if (mounted) {
          showSuccess(context, 'नया बैंक खाता सेव हुआ / Bank details saved');
          Navigator.pop(context, createdId);
        }
      }
    } catch (_) {
      if (mounted) {
        showError(context,
            'बैंक विवरण सेव नहीं हो सका / Could not save bank details');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final partiesAsync = ref.watch(partiesStreamProvider(''));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit
            ? 'बैंक विवरण बदलें / Edit Bank Details'
            : 'नया बैंक खाता / Add Bank Details'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            VoiceTextFormField(
              controller: _nameCtrl,
              labelText: 'लाभार्थी नाम / Beneficiary Name *',
              hintText: 'e.g. PRADIP THAKUR',
              prefixIcon: const Icon(Icons.person_outline_rounded),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'नाम डालें / Enter beneficiary name';
                if (t.length > 200) return 'अधिकतम 200 अक्षर / Max 200 chars';
                return null;
              },
            ),
            const SizedBox(height: 14),
            VoiceTextFormField(
              controller: _nickCtrl,
              labelText: 'उपनाम / Beneficiary Nick Name *',
              hintText: 'e.g. BUA THAKUR',
              prefixIcon: const Icon(Icons.badge_outlined),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'उपनाम डालें / Enter nick name';
                if (t.length > 150) return 'अधिकतम 150 अक्षर / Max 150 chars';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _accountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'खाता संख्या / Account Number *',
                hintText: '9 to 20 digit bank account number',
                prefixIcon: Icon(Icons.account_balance_rounded),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'खाता नंबर डालें / Enter account number';
                if (t.length < 6 || t.length > 40) {
                  return 'सही खाता नंबर डालें / Enter valid account number';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ifscCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'IFSC Code',
                      hintText: 'e.g. BKID0004580',
                      prefixIcon: Icon(Icons.qr_code_rounded),
                    ),
                    validator: (v) {
                      final t = v?.trim() ?? '';
                      if (t.length > 20) return 'Max 20 chars';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _bankCtrl,
                    decoration: const InputDecoration(
                      labelText: 'बैंक / Bank Name',
                      hintText: 'e.g. BOI, HDFC, SBI',
                    ),
                    validator: (v) {
                      final t = v?.trim() ?? '';
                      if (t.length > 120) return 'Max 120 chars';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _upiCtrl,
              decoration: const InputDecoration(
                labelText: 'UPI ID (वैकल्पिक / Optional)',
                hintText: 'e.g. name@ybl or 98xxxx@oksbi',
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.length > 150) return 'Max 150 chars';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'मोबाइल / Phone (Optional)',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.length > 15) return 'Max 15 chars';
                return null;
              },
            ),
            const SizedBox(height: 14),
            partiesAsync.when(
              data: (parties) {
                final validLinked = parties.any((p) => p.id == _linkedPartyId)
                    ? _linkedPartyId
                    : null;
                return DropdownButtonFormField<String?>(
                  initialValue: validLinked,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'पार्टी से जोड़ें / Link to Party (Optional)',
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('कोई लिंक नहीं / No linked party'),
                    ),
                    ...parties.map(
                      (p) => DropdownMenuItem<String?>(
                        value: p.id,
                        child: Text(
                          '${p.name}${p.village != null ? ' (${p.village})' : ''}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _linkedPartyId = v),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 14),
            VoiceTextFormField(
              controller: _notesCtrl,
              labelText: 'नोट्स / Notes',
              prefixIcon: const Icon(Icons.notes_rounded),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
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
                    : const Icon(Icons.save_rounded),
                label: Text(_isEdit
                    ? 'अपडेट करें / Update'
                    : 'सेव करें / Save Bank Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
