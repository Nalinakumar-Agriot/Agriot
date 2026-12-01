import 'package:argiot/src/app/modules/manager/controller/advance_controller.dart';
import 'package:argiot/src/app/modules/manager/model/advance_model.dart';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/core/app_colors.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class AdvanceEditView extends StatefulWidget {
  const AdvanceEditView({super.key});

  @override
  State<AdvanceEditView> createState() => _AdvanceEditViewState();
}

class _AdvanceEditViewState extends State<AdvanceEditView> {
  static const _methods = [
    'Bank Transfer Wire',
    'Hard Cash Handout',
    'Instant UPI',
    'Certified Paper Cheque',
  ];
  static const _methodAliases = {
    'Cash': 'Hard Cash Handout',
    'Bank Transfer': 'Bank Transfer Wire',
    'UPI': 'Instant UPI',
    'Instant UPI / PhonePe': 'Instant UPI',
    'Cheque': 'Certified Paper Cheque',
  };
  static const _allowedExtensions = [
    'pdf',
    'png',
    'jpg',
    'jpeg',
    'webp',
    'doc',
    'docx',
    'xls',
    'xlsx',
  ];

  late final AdvanceRecord _advance;
  late final AdvanceController _controller;
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late DateTime _paymentDate;
  late String _paymentMethod;
  String? _documentFilePath;
  String? _documentFileName;
  bool _clearDocument = false;
  bool _isSubmitting = false;
  bool _isRedirectingSettledAdvance = false;

  @override
  void initState() {
    super.initState();
    _advance = Get.arguments as AdvanceRecord;
    _controller = Get.find<AdvanceController>();
    _amountController = TextEditingController(text: _advance.amount);
    _descriptionController = TextEditingController(text: _advance.description);
    _paymentDate = DateTime.tryParse(_advance.date) ?? DateTime.now();
    _paymentMethod = _methods.contains(_advance.paymentMethod)
        ? _advance.paymentMethod
        : _methodAliases[_advance.paymentMethod] ?? 'Bank Transfer Wire';
    if (_advance.isPaid) {
      _isRedirectingSettledAdvance = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Get.back();
        Get.snackbar(
          'Advance is settled',
          'Settled advances can no longer be edited.',
          snackPosition: SnackPosition.BOTTOM,
        );
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: const CustomAppBar(titleText: 'Edit Advance'),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Staff Member'),
            const SizedBox(height: 6),
            TextFormField(
              initialValue: _advance.staffLabel,
              readOnly: true,
              decoration: _decoration(
                fillColor: const Color(0xFFF1F5F9),
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            _label('Advance Amount (₹) *'),
            const SizedBox(height: 6),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                TextInputFormatter.withFunction((oldValue, newValue) {
                  if (RegExp(
                    r'^\d{0,5}(\.\d{0,2})?$',
                  ).hasMatch(newValue.text)) {
                    return newValue;
                  }
                  return oldValue;
                }),
              ],
              decoration: _decoration(
                prefixIcon: const Icon(Icons.currency_rupee_rounded),
                hintText: 'Enter amount',
              ),
            ),
            const SizedBox(height: 16),
            _label('Payment Date'),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _pickPaymentDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 17),
                label: Text(DateFormat('dd MMM yyyy').format(_paymentDate)),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 13,
                  ),
                  side: const BorderSide(color: Color(0xFFE5E7EB)),
                  foregroundColor: AppColors.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _label('Payment Type *'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              isExpanded: true,
              decoration: _decoration(
                prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
              ),
              items: _methods
                  .map(
                    (method) => DropdownMenuItem(
                      value: method,
                      child: Text(
                        method == 'Instant UPI'
                            ? 'Instant UPI / PhonePe'
                            : method,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _paymentMethod = value);
              },
            ),
            const SizedBox(height: 16),
            _label('Description'),
            const SizedBox(height: 6),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: _decoration(hintText: 'Optional notes...'),
            ),
            const SizedBox(height: 16),
            _label('Bill / Receipt Attachment'),
            const SizedBox(height: 6),
            _buildAttachmentField(),
            const SizedBox(height: 6),
            const Text(
              'PDF, image or Office document (max 10 MB). A new file replaces the current one.',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: _isSubmitting || _isRedirectingSettledAdvance
                ? null
                : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Update Advance',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ),
    ),
  );

  Widget _buildAttachmentField() {
    final currentFile =
        _advance.documentFile?.isNotEmpty == true && !_clearDocument;
    final selectedFile = _documentFilePath != null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          if (currentFile)
            Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _advance.documentFileName.isEmpty
                        ? 'Current bill / receipt'
                        : _advance.documentFileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                IconButton(
                  onPressed: () => _openAttachment(_advance.documentFile!),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  tooltip: 'View current attachment',
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: () => setState(() => _clearDocument = true),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: Color(0xFFDC3545),
                  ),
                  tooltip: 'Remove attachment',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          if (selectedFile)
            Row(
              children: [
                const Icon(
                  Icons.attach_file,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _documentFileName ?? 'Selected file',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _documentFilePath = null;
                    _documentFileName = null;
                  }),
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: 'Cancel selected file',
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _pickAttachment,
              icon: const Icon(Icons.attach_file, size: 17),
              label: Text(
                currentFile || selectedFile
                    ? 'Replace attachment'
                    : 'Choose file',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: AppColors.textSecondary,
    ),
  );

  InputDecoration _decoration({
    String? hintText,
    Widget? prefixIcon,
    Color fillColor = const Color(0xFFF8FAFC),
  }) => InputDecoration(
    hintText: hintText,
    prefixIcon: prefixIcon,
    filled: true,
    fillColor: fillColor,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary),
    ),
  );

  Future<void> _pickPaymentDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) setState(() => _paymentDate = selected);
  }

  Future<void> _pickAttachment() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      if (file.size > 10 * 1024 * 1024) {
        Get.snackbar(
          'Attachment too large',
          'Choose a bill or receipt up to 10 MB.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      if (file.path == null || file.path!.isEmpty) {
        Get.snackbar(
          'Attachment unavailable',
          'Choose a file that can be accessed by the app.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      setState(() {
        _documentFilePath = file.path;
        _documentFileName = file.name;
      });
    } on PlatformException catch (error) {
      Get.snackbar(
        'Unable to select attachment',
        error.message ?? error.code,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _openAttachment(String fileUrl) async {
    final uri = Uri.tryParse(fileUrl);
    if (uri == null || !uri.hasScheme) {
      Get.snackbar(
        'Unable to open attachment',
        'The saved attachment URL is invalid.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        Get.snackbar(
          'Unable to open attachment',
          'No app could open this bill or receipt.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on PlatformException catch (error) {
      Get.snackbar(
        'Unable to open attachment',
        error.message ?? error.code,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _submit() async {
    final amount = _amountController.text.trim();
    final parsedAmount = double.tryParse(amount);
    if (parsedAmount == null || !parsedAmount.isFinite || parsedAmount <= 0) {
      Get.snackbar(
        'Invalid amount',
        'Please enter an advance amount greater than 0.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (parsedAmount > 99999) {
      Get.snackbar(
        'Invalid amount',
        'Maximum advance amount allowed is ₹99,999.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final updated = await _controller.updateAdvance(
        advanceId: _advance.id,
        amount: amount,
        paymentMethod: _paymentMethod,
        date: _paymentDate,
        description: _descriptionController.text.trim(),
        documentFilePath: _documentFilePath,
        clearDocument: _clearDocument,
      );
      Get.back(result: updated);
      Get.snackbar(
        'Success',
        'Advance updated successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Unable to update advance',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
