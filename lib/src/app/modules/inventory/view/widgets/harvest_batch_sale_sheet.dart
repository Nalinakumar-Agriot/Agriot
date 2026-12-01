import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/app_colors.dart';
import '../../controller/inventory_controller.dart';
import '../../model/harvest_stock_model.dart';

Future<void> showHarvestBatchSaleSheet(
  BuildContext context, {
  required HarvestStockItem item,
  required HarvestStockBatch batch,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
  ),
  builder: (_) => _HarvestBatchSaleSheet(item: item, batch: batch),
);

class _HarvestBatchSaleSheet extends StatefulWidget {
  final HarvestStockItem item;
  final HarvestStockBatch batch;

  const _HarvestBatchSaleSheet({required this.item, required this.batch});

  @override
  State<_HarvestBatchSaleSheet> createState() => _HarvestBatchSaleSheetState();
}

class _HarvestBatchSaleSheetState extends State<_HarvestBatchSaleSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _customerController;
  late final TextEditingController _phoneController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;
  late final TextEditingController _paidController;
  bool _isSubmitting = false;
  bool _paidWasEdited = false;
  bool _updatingPaid = false;
  String _paymentMethod = 'Cash';

  double get _quantity => double.tryParse(_quantityController.text) ?? 0;
  double get _price => double.tryParse(_priceController.text) ?? 0;
  double get _total => _quantity * _price;
  double get _paid => double.tryParse(_paidController.text) ?? 0;

  @override
  void initState() {
    super.initState();
    _customerController = TextEditingController();
    _phoneController = TextEditingController();
    _quantityController = TextEditingController(
      text: widget.batch.availableQty.toString(),
    );
    final initialPrice = widget.batch.price > 0
        ? widget.batch.price
        : widget.item.pricePerMt;
    _priceController = TextEditingController(
      text: initialPrice > 0 ? initialPrice.toString() : '',
    );
    _paidController = TextEditingController(
      text: (_quantity * initialPrice).toStringAsFixed(2),
    );
    _quantityController.addListener(_recalculate);
    _priceController.addListener(_recalculate);
    _paidController.addListener(_onPaidChanged);
  }

  @override
  void dispose() {
    _quantityController.removeListener(_recalculate);
    _priceController.removeListener(_recalculate);
    _paidController.removeListener(_onPaidChanged);
    _customerController.dispose();
    _phoneController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _paidController.dispose();
    super.dispose();
  }

  void _recalculate() {
    if (!_paidWasEdited) {
      _updatingPaid = true;
      _paidController.text = _total.toStringAsFixed(2);
      _updatingPaid = false;
    }
    if (mounted) setState(() {});
  }

  void _onPaidChanged() {
    if (!_updatingPaid) _paidWasEdited = true;
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    final error = await Get.find<InventoryController>().sellHarvestBatch(
      item: widget.item,
      batch: widget.batch,
      customerName: _customerController.text.trim(),
      customerPhone: _phoneController.text.trim(),
      quantity: _quantity,
      price: _price,
      amountPaid: _paid,
      paymentMethod: _paymentMethod,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _isSubmitting = false);
      Get.snackbar(
        'Unable to record sale',
        error,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    Navigator.of(context).pop();
    Get.snackbar(
      'Sale recorded',
      'Batch #${widget.batch.batchNo} sale saved.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  InputDecoration _decoration(String label, {String? suffix}) =>
      InputDecoration(
        labelText: label,
        suffixText: suffix,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
      );

  String? _validateNumber(
    String? value, {
    required String label,
    double? maximum,
    bool allowZero = false,
  }) {
    final parsed = double.tryParse(value ?? '');
    if (parsed == null ||
        !parsed.isFinite ||
        parsed < 0 ||
        (!allowZero && parsed == 0)) {
      return 'Enter a valid $label.';
    }
    if (maximum != null && parsed > maximum) {
      return 'Cannot exceed ${maximum.toStringAsFixed(2)}.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Sell Batch #${widget.batch.batchNo}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${widget.item.cropName} • ${widget.item.farmName} • '
                'Available ${widget.batch.availableQty.toStringAsFixed(2)} '
                '${widget.batch.unit}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _customerController,
                enabled: !_isSubmitting,
                decoration: _decoration('Customer name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the customer name.'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneController,
                enabled: !_isSubmitting,
                keyboardType: TextInputType.phone,
                decoration: _decoration('Customer mobile (optional)'),
                validator: (value) {
                  final phone = (value ?? '').trim();
                  if (phone.isNotEmpty &&
                      !RegExp(r'^[0-9]{10,13}$').hasMatch(phone)) {
                    return 'Enter 10 to 13 digits.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      enabled: !_isSubmitting,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _decoration('Quantity', suffix: batchUnit),
                      validator: (value) => _validateNumber(
                        value,
                        label: 'quantity',
                        maximum: widget.batch.availableQty,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      enabled: !_isSubmitting,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _decoration('Price per unit', suffix: '₹'),
                      validator: (value) =>
                          _validateNumber(value, label: 'price'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Sale total: ₹${_total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _paidController,
                      enabled: !_isSubmitting,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _decoration('Amount received', suffix: '₹'),
                      validator: (value) => _validateNumber(
                        value,
                        label: 'amount received',
                        maximum: _total,
                        allowZero: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _paymentMethod,
                      isExpanded: true,
                      decoration: _decoration('Payment method'),
                      items: const ['Cash', 'UPI', 'Bank Transfer', 'Cheque']
                          .map((method) => DropdownMenuItem(
                              value: method,
                              child: Text(
                                method,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ))
                          .toList(),
                      onChanged: _isSubmitting
                          ? null
                          : (value) {
                              if (value != null) {
                                setState(() => _paymentMethod = value);
                              }
                            },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.point_of_sale_rounded),
                  label: Text(_isSubmitting ? 'Saving sale...' : 'Record sale'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  String get batchUnit => widget.batch.unit;
}
