// lib/features/payments/screens/add_contact_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/app_utils.dart';
import '../../../core/widgets/voice_text_field.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';

class AddContactScreen extends ConsumerStatefulWidget {
  final ContactsTableData? contact;
  final String? initialName;
  final String? initialPhone;
  final String? initialUpiId;

  const AddContactScreen({
    super.key,
    this.contact,
    this.initialName,
    this.initialPhone,
    this.initialUpiId,
  });

  @override
  ConsumerState<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends ConsumerState<AddContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _altPhoneCtrl = TextEditingController();
  final _orgCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  bool get _isEdit => widget.contact != null;

  @override
  void initState() {
    super.initState();
    final c = widget.contact;
    if (c != null) {
      _nameCtrl.text = c.name;
      _phoneCtrl.text = c.phone;
      _altPhoneCtrl.text = c.altPhone ?? '';
      _orgCtrl.text = c.organization ?? '';
      _upiCtrl.text = c.upiId ?? '';
      _notesCtrl.text = c.notes ?? '';
    } else {
      if (widget.initialName != null) _nameCtrl.text = widget.initialName!;
      if (widget.initialPhone != null) _phoneCtrl.text = widget.initialPhone!;
      if (widget.initialUpiId != null) _upiCtrl.text = widget.initialUpiId!;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _altPhoneCtrl.dispose();
    _orgCtrl.dispose();
    _upiCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final repo = ref.read(appRepositoryProvider);
      final name = _nameCtrl.text.trim();
      final phone = _phoneCtrl.text.trim();
      final altPhone =
          _altPhoneCtrl.text.trim().isEmpty ? null : _altPhoneCtrl.text.trim();
      final org = _orgCtrl.text.trim().isEmpty ? null : _orgCtrl.text.trim();
      final upi = _upiCtrl.text.trim().isEmpty ? null : _upiCtrl.text.trim();
      final notes =
          _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim();

      if (_isEdit) {
        await repo.updateContact(
          widget.contact!.id,
          name: name,
          phone: phone,
          altPhone: altPhone,
          organization: org,
          upiId: upi,
          linkedBeneficiaryId: widget.contact!.linkedBeneficiaryId,
          linkedPartyId: widget.contact!.linkedPartyId,
          notes: notes,
        );
        if (mounted) {
          showSuccess(context, 'संपर्क अपडेट हुआ / Contact updated');
          Navigator.pop(context, widget.contact!.id);
        }
      } else {
        final existing = await repo.getContactByPhone(phone);
        if (existing != null && mounted) {
          showError(
            context,
            'यह नंबर पहले से सेव है (${existing.name}) / Phone already exists',
          );
          setState(() => _saving = false);
          return;
        }
        final createdId = await repo.createContact(
          name: name,
          phone: phone,
          altPhone: altPhone,
          organization: org,
          upiId: upi,
          notes: notes,
        );
        if (mounted) {
          showSuccess(context, 'संपर्क सेव हुआ / Contact saved');
          Navigator.pop(context, createdId);
        }
      }
    } catch (_) {
      if (mounted) {
        showError(context, 'संपर्क सेव नहीं हो सका / Could not save contact');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit
            ? 'संपर्क बदलें / Edit Contact'
            : 'नया संपर्क / Add Contact'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            VoiceTextFormField(
              controller: _nameCtrl,
              labelText: 'नाम / Name *',
              prefixIcon: const Icon(Icons.person_outline_rounded),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'नाम डालें / Enter name';
                if (t.length > 200) return 'Max 200 chars';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'मोबाइल नंबर / Mobile Number *',
                prefixIcon: Icon(Icons.phone_rounded),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.length < 6 || t.length > 20) {
                  return 'सही मोबाइल नंबर डालें / Enter valid phone';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _altPhoneCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'दूसरा नंबर / Alt Phone (Optional)',
                prefixIcon: Icon(Icons.phone_android_rounded),
              ),
            ),
            const SizedBox(height: 14),
            VoiceTextFormField(
              controller: _orgCtrl,
              labelText: 'दुकान / स्थान / Organization',
              prefixIcon: const Icon(Icons.store_outlined),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _upiCtrl,
              decoration: const InputDecoration(
                labelText: 'UPI ID (Optional)',
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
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
                    : 'सेव करें / Save Contact'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
