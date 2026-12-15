// lib/features/payments/widgets/upi_screenshot_import_sheet.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/local/local_database.dart';
import '../../../data/repositories/providers.dart';
import '../../../services/upi_screenshot_parser.dart';
import '../../../services/upi_share_service.dart';
import '../screens/add_beneficiary_screen.dart';
import '../screens/add_contact_screen.dart';
import '../screens/beneficiary_detail_screen.dart';
import '../screens/contact_detail_screen.dart';

/// Shared helper to process a PhonePe / GPay / Paytm / UPI screenshot:
/// 1. Extracts text via offline Android ML Kit OCR
/// 2. Extracts Receiver Name, Receiver Mobile, Amount, Sender Name, UPI App/ID & UTR
/// 3. Matches against both Word Bank Beneficiaries and Contacts CSV directory
/// 4. Auto-saves on unambiguous high-confidence match (with Undo) or opens review sheet.
class UpiImportCoordinator {
  UpiImportCoordinator._();

  static Future<void> handleImagePath(
    BuildContext context,
    WidgetRef ref,
    String imagePath, {
    bool allowAutoSave = true,
  }) async {
    final shareService = ref.read(upiShareServiceProvider);
    final repo = ref.read(appRepositoryProvider);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                  'स्क्रीनशॉट पढ़ा जा रहा है...\nReading payment screenshot...'),
            ),
          ],
        ),
      ),
    );

    ParsedUpiReceipt? parsed;
    String defaultSender = '';
    try {
      await repo.ensureBeneficiariesSeeded();
      await repo.ensureContactsSeeded();
      final beneficiaries = await repo.getBeneficiaries();
      final contacts = await repo.getContacts();
      defaultSender = await shareService.getDefaultSenderName();
      final ocr = await shareService.extractTextFromImage(imagePath);
      parsed = UpiScreenshotParser.parse(
        ocr.fullText,
        beneficiaries,
        contacts: contacts,
        orderedLines: ocr.lines,
      );
    } catch (_) {
      parsed = null;
    }

    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    if (!context.mounted) return;

    if (parsed == null) {
      showError(
        context,
        'स्क्रीनशॉट नहीं पढ़ा जा सका / Could not read screenshot text',
      );
      return;
    }

    // Duplicate UTR guard before auto-save
    if (parsed.utrReference != null) {
      final dup = await repo.getBankPaymentByUtr(parsed.utrReference!);
      if (dup != null && context.mounted) {
        final dupBen = dup.beneficiaryId == null
            ? null
            : await repo.getBeneficiaryById(dup.beneficiaryId!);
        final dupContact = dup.contactId == null
            ? null
            : await repo.getContactById(dup.contactId!);
        if (!context.mounted) return;
        final label =
            dupBen?.nickName ?? dupContact?.name ?? dup.receiverName ?? 'Saved';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.orange.shade800,
            behavior: SnackBarBehavior.floating,
            content: Text(
              'UTR ${parsed.utrReference} पहले से सेव है ($label)',
            ),
            action: (dupBen == null && dupContact == null)
                ? null
                : SnackBarAction(
                    label: 'View',
                    textColor: Colors.white,
                    onPressed: () {
                      if (dupBen != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BeneficiaryDetailScreen(
                              beneficiaryId: dupBen.id,
                            ),
                          ),
                        );
                      } else if (dupContact != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ContactDetailScreen(
                              contactId: dupContact.id,
                            ),
                          ),
                        );
                      }
                    },
                  ),
          ),
        );
        return;
      }
    }

    final autoSavePref = await shareService.isAutoSaveEnabled();
    final matchedBen =
        (parsed.bestMatch != null && parsed.bestMatch!.score >= 82)
            ? parsed.bestMatch!.beneficiary
            : null;
    final matchedContact = (parsed.bestContactMatch != null &&
            parsed.bestContactMatch!.score >= 75)
        ? parsed.bestContactMatch!.contact
        : null;

    if (allowAutoSave &&
        autoSavePref &&
        parsed.isHighConfidenceUniqueMatch &&
        (matchedBen != null || matchedContact != null)) {
      final resolvedName =
          parsed.payeeName ?? matchedBen?.nickName ?? matchedContact?.name;
      final resolvedMobile = parsed.resolvedReceiverMobile ??
          matchedBen?.phone ??
          matchedContact?.phone;
      final resolvedSender = (parsed.senderName?.isNotEmpty == true)
          ? parsed.senderName
          : (defaultSender.isNotEmpty ? defaultSender : null);

      try {
        final savedId = await repo.createBankPayment(
          beneficiaryId: matchedBen?.id,
          contactId: matchedContact?.id,
          receiverName: resolvedName,
          receiverMobile: resolvedMobile,
          senderName: resolvedSender,
          amount: parsed.amount!,
          paymentDate: parsed.paymentDate,
          paymentTime: parsed.paymentTime,
          status: parsed.status == 'pending' ? 'pending' : 'done',
          paymentChannel: parsed.paymentChannel,
          sourceApp: parsed.sourceApp,
          utrReference: parsed.utrReference,
          upiIdUsed: parsed.upiId ?? matchedBen?.upiId ?? matchedContact?.upiId,
          screenshotPath: imagePath,
          notes: 'Auto-saved from ${parsed.sourceApp} screenshot',
        );

        if (!context.mounted) return;
        final displayTarget =
            matchedBen?.nickName ?? matchedContact?.name ?? resolvedName ?? '';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.moneyIn,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 6),
            content: Text(
              '✅ ${formatRupees(parsed.amount!)} saved to $displayTarget${resolvedMobile != null ? ' ($resolvedMobile)' : ''} • ${parsed.sourceApp}',
            ),
            action: SnackBarAction(
              label: 'Undo',
              textColor: Colors.white,
              onPressed: () {
                repo.deleteBankPayment(savedId);
              },
            ),
          ),
        );
        return;
      } catch (_) {
        // Fall back to interactive confirmation sheet if auto-save fails
      }
    }

    if (!context.mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => UpiScreenshotImportSheet(
        imagePath: imagePath,
        parsed: parsed!,
        defaultSenderName: defaultSender,
      ),
    );
  }
}

class UpiScreenshotImportSheet extends ConsumerStatefulWidget {
  final String imagePath;
  final ParsedUpiReceipt parsed;
  final String defaultSenderName;

  const UpiScreenshotImportSheet({
    super.key,
    required this.imagePath,
    required this.parsed,
    this.defaultSenderName = '',
  });

  @override
  ConsumerState<UpiScreenshotImportSheet> createState() =>
      _UpiScreenshotImportSheetState();
}

class _UpiScreenshotImportSheetState
    extends ConsumerState<UpiScreenshotImportSheet> {
  final _receiverNameCtrl = TextEditingController();
  final _receiverMobileCtrl = TextEditingController();
  final _senderNameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _upiIdCtrl = TextEditingController();
  final _utrCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  BeneficiariesTableData? _selectedBeneficiary;
  ContactsTableData? _selectedContact;
  late DateTime _paymentDate;
  late String _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.parsed;
    if (p.bestMatch != null) {
      _selectedBeneficiary = p.bestMatch!.beneficiary;
    }
    if (p.bestContactMatch != null) {
      _selectedContact = p.bestContactMatch!.contact;
    }

    _receiverNameCtrl.text = p.payeeName ??
        _selectedBeneficiary?.nickName ??
        _selectedContact?.name ??
        '';
    _receiverMobileCtrl.text = p.resolvedReceiverMobile ?? '';
    _senderNameCtrl.text = p.senderName ?? widget.defaultSenderName;
    if (p.amount != null && p.amount! > 0) {
      _amountCtrl.text = p.amount!
          .toStringAsFixed(p.amount == p.amount!.roundToDouble() ? 0 : 2);
    }
    _upiIdCtrl.text =
        p.upiId ?? _selectedBeneficiary?.upiId ?? _selectedContact?.upiId ?? '';
    _utrCtrl.text = p.utrReference ?? '';
    _notesCtrl.text = 'From ${p.sourceApp} screenshot';
    _paymentDate = p.paymentDate;
    _status = p.status == 'pending' ? 'pending' : 'done';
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
    _searchCtrl.dispose();
    super.dispose();
  }

  void _selectBeneficiary(BeneficiariesTableData b) {
    setState(() {
      _selectedBeneficiary = b;
      if (_receiverNameCtrl.text.trim().isEmpty) {
        _receiverNameCtrl.text = b.nickName;
      }
      if (_receiverMobileCtrl.text.trim().isEmpty &&
          b.phone != null &&
          b.phone!.isNotEmpty) {
        _receiverMobileCtrl.text = b.phone!;
      }
      if (_upiIdCtrl.text.trim().isEmpty && b.upiId != null) {
        _upiIdCtrl.text = b.upiId!;
      }
    });
  }

  void _selectContact(ContactsTableData c) {
    setState(() {
      _selectedContact = c;
      if (_receiverNameCtrl.text.trim().isEmpty) {
        _receiverNameCtrl.text = c.name;
      }
      if (_receiverMobileCtrl.text.trim().isEmpty) {
        _receiverMobileCtrl.text = c.phone;
      }
      if (_upiIdCtrl.text.trim().isEmpty && c.upiId != null) {
        _upiIdCtrl.text = c.upiId!;
      }
    });
  }

  Future<void> _save() async {
    final rName = _receiverNameCtrl.text.trim();
    if (_selectedBeneficiary == null &&
        _selectedContact == null &&
        rName.isEmpty) {
      showError(context,
          'प्राप्तकर्ता चुनें या नाम लिखें / Select or enter receiver');
      return;
    }
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (amount <= 0) {
      showError(context, 'सही राशि डालें / Enter valid amount');
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(appRepositoryProvider);
      final utr = _utrCtrl.text.trim().isEmpty ? null : _utrCtrl.text.trim();
      if (utr != null) {
        final dup = await repo.getBankPaymentByUtr(utr);
        if (dup != null && mounted) {
          showError(
            context,
            'UTR $utr पहले से दर्ज है / Duplicate UTR',
          );
          setState(() => _saving = false);
          return;
        }
      }

      await repo.createBankPayment(
        beneficiaryId: _selectedBeneficiary?.id,
        contactId: _selectedContact?.id,
        receiverName: rName.isEmpty
            ? (_selectedBeneficiary?.nickName ?? _selectedContact?.name)
            : rName,
        receiverMobile: _receiverMobileCtrl.text.trim().isEmpty
            ? null
            : _receiverMobileCtrl.text.trim(),
        senderName: _senderNameCtrl.text.trim().isEmpty
            ? null
            : _senderNameCtrl.text.trim(),
        amount: amount,
        paymentDate: _paymentDate,
        paymentTime: widget.parsed.paymentTime,
        status: _status,
        paymentChannel: widget.parsed.paymentChannel,
        sourceApp: widget.parsed.sourceApp,
        utrReference: utr,
        upiIdUsed:
            _upiIdCtrl.text.trim().isEmpty ? null : _upiIdCtrl.text.trim(),
        screenshotPath: widget.imagePath,
        notes: _notesCtrl.text.trim(),
      );

      if (mounted) {
        final label = _selectedBeneficiary?.nickName ??
            _selectedContact?.name ??
            _receiverNameCtrl.text.trim();
        showSuccess(context, '${formatRupees(amount)} सेव हुआ ($label)');
        Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) {
        showError(context, 'सेव नहीं हो सका / Could not save transaction');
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

    final q = _searchCtrl.text.trim().toLowerCase();
    final filteredBens = q.isEmpty
        ? const <BeneficiariesTableData>[]
        : beneficiaries
            .where((b) =>
                b.nickName.toLowerCase().contains(q) ||
                b.beneficiaryName.toLowerCase().contains(q) ||
                b.accountNumber.contains(q) ||
                (b.phone?.contains(q) ?? false))
            .take(8)
            .toList();
    final filteredContacts = q.isEmpty
        ? const <ContactsTableData>[]
        : contacts
            .where((c) =>
                c.name.toLowerCase().contains(q) ||
                c.phone.contains(q) ||
                (c.altPhone?.contains(q) ?? false))
            .take(8)
            .toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        expand: false,
        builder: (ctx, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (File(widget.imagePath).existsSync())
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(widget.imagePath),
                      width: 52,
                      height: 68,
                      fit: BoxFit.cover,
                    ),
                  ),
                if (File(widget.imagePath).existsSync())
                  const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.parsed.sourceApp} स्क्रीनशॉट / Payment Import',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (widget.parsed.senderName != null)
                        Text(
                          'Sender: ${widget.parsed.senderName}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      if (widget.parsed.upiId != null)
                        Text(
                          'UPI: ${widget.parsed.upiId}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.primary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (widget.parsed.status == 'failed') ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: const Text(
                  '⚠️ स्क्रीनशॉट में भुगतान FAILED दिख रहा है / Screenshot shows FAILED status.',
                  style:
                      TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                ),
              ),
            ],
            const SizedBox(height: 12),

            if (widget.parsed.candidates.isNotEmpty) ...[
              const Text(
                'बैंक खाते सुझाव / Bank Matches:',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: widget.parsed.candidates.map((cand) {
                  final isSel = _selectedBeneficiary?.id == cand.beneficiary.id;
                  final acc = cand.beneficiary.accountNumber;
                  final tail =
                      acc.length > 4 ? acc.substring(acc.length - 4) : acc;
                  return ChoiceChip(
                    selected: isSel,
                    label: Text('${cand.beneficiary.nickName} ••$tail'),
                    onSelected: (_) => _selectBeneficiary(cand.beneficiary),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],

            if (widget.parsed.contactCandidates.isNotEmpty) ...[
              const Text(
                'संपर्क सुझाव / Contact Matches:',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: widget.parsed.contactCandidates.map((cand) {
                  final isSel = _selectedContact?.id == cand.contact.id;
                  return ChoiceChip(
                    selected: isSel,
                    label: Text('${cand.contact.name} (${cand.contact.phone})'),
                    onSelected: (_) => _selectContact(cand.contact),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
            ],

            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                labelText: 'खाता या संपर्क खोजें / Search Bank or Contact',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Add Bank Beneficiary',
                      icon: const Icon(Icons.account_balance_rounded),
                      onPressed: () async {
                        final newId = await Navigator.push<String>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddBeneficiaryScreen(
                              initialName: widget.parsed.payeeName,
                              initialUpiId: widget.parsed.upiId,
                              initialIfsc: widget.parsed.ifscCode,
                            ),
                          ),
                        );
                        if (newId != null && mounted) {
                          final fresh = await ref
                              .read(appRepositoryProvider)
                              .getBeneficiaryById(newId);
                          if (fresh != null && mounted) {
                            _selectBeneficiary(fresh);
                          }
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Add Contact',
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      onPressed: () async {
                        final newId = await Navigator.push<String>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddContactScreen(
                              initialName: _receiverNameCtrl.text.trim(),
                              initialPhone: _receiverMobileCtrl.text.trim(),
                              initialUpiId: _upiIdCtrl.text.trim(),
                            ),
                          ),
                        );
                        if (newId != null && mounted) {
                          final fresh = await ref
                              .read(appRepositoryProvider)
                              .getContactById(newId);
                          if (fresh != null && mounted) {
                            _selectContact(fresh);
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (q.isNotEmpty) ...[
              const SizedBox(height: 6),
              Container(
                constraints: const BoxConstraints(maxHeight: 180),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ...filteredBens.map((b) {
                      final tail = b.accountNumber.length > 4
                          ? b.accountNumber
                              .substring(b.accountNumber.length - 4)
                          : b.accountNumber;
                      return ListTile(
                        dense: true,
                        leading:
                            const Icon(Icons.account_balance_rounded, size: 18),
                        title: Text('${b.nickName} (••$tail)'),
                        subtitle: Text(
                            '${b.beneficiaryName}${b.phone != null ? ' • ${b.phone}' : ''}'),
                        onTap: () {
                          _selectBeneficiary(b);
                          _searchCtrl.clear();
                        },
                      );
                    }),
                    ...filteredContacts.map((c) {
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.phone_rounded, size: 18),
                        title: Text(c.name),
                        subtitle: Text(c.phone),
                        onTap: () {
                          _selectContact(c);
                          _searchCtrl.clear();
                        },
                      );
                    }),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),

            // ── ALL 5 EXTRACTED PAYMENT DETAILS ──
            TextField(
              controller: _receiverNameCtrl,
              decoration: const InputDecoration(
                labelText: 'प्राप्तकर्ता नाम / Receiver Name *',
                prefixIcon: Icon(Icons.person_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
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
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'राशि (₹) / Amount *',
                      prefixIcon: Icon(Icons.currency_rupee_rounded),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _senderNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'भेजने वाला / Sender Name',
                      prefixIcon: Icon(Icons.account_circle_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _paymentDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 7)),
                      );
                      if (picked != null && mounted) {
                        setState(() => _paymentDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Date'),
                      child: Text(
                        DateFormat('dd MMM yyyy').format(_paymentDate),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _upiIdCtrl,
                    decoration: InputDecoration(
                      labelText: '${widget.parsed.sourceApp} UPI ID',
                      prefixIcon: const Icon(Icons.alternate_email_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _utrCtrl,
                    decoration: const InputDecoration(
                      labelText: 'UTR / Ref No.',
                      prefixIcon: Icon(Icons.receipt_long_rounded),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    selected: _status == 'done',
                    label: const Center(child: Text('✅ पूरा / Done')),
                    onSelected: (_) => setState(() => _status = 'done'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    selected: _status == 'pending',
                    label: const Center(child: Text('⏳ बाकी / Pending')),
                    onSelected: (_) => setState(() => _status = 'pending'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'नोट्स / Notes',
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.check_circle_rounded),
                label: const Text('पुष्टि करें और सेव करें / Confirm & Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
