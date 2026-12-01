import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_colors.dart';
import 'inputfiled_lable_text.dart';

class LedgerFilterValues {
  final String? category;
  final String? customer;
  final String? farm;
  final String? paymentMethod;
  final String? inventoryQuery;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool outstandingOnly;

  const LedgerFilterValues({
    this.category,
    this.customer,
    this.farm,
    this.paymentMethod,
    this.inventoryQuery,
    this.fromDate,
    this.toDate,
    this.outstandingOnly = false,
  });
}

class LedgerFilterBottomSheet extends StatefulWidget {
  final List<String> categories;
  final List<String> customers;
  final List<String> farms;
  final List<String> paymentMethods;
  final bool showCustomer;
  final bool showFarm;
  final bool showInventorySearch;
  final LedgerFilterValues initial;

  const LedgerFilterBottomSheet({
    super.key,
    required this.categories,
    required this.customers,
    required this.farms,
    required this.paymentMethods,
    required this.initial,
    this.showCustomer = false,
    this.showFarm = false,
    this.showInventorySearch = false,
  });

  static Future<LedgerFilterValues?> show({
    required BuildContext context,
    required List<String> categories,
    required List<String> customers,
    required List<String> farms,
    required List<String> paymentMethods,
    required LedgerFilterValues initial,
    bool showCustomer = false,
    bool showFarm = false,
    bool showInventorySearch = false,
  }) => showModalBottomSheet<LedgerFilterValues>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => LedgerFilterBottomSheet(
      categories: categories,
      customers: customers,
      farms: farms,
      paymentMethods: paymentMethods,
      initial: initial,
      showCustomer: showCustomer,
      showFarm: showFarm,
      showInventorySearch: showInventorySearch,
    ),
  );

  @override
  State<LedgerFilterBottomSheet> createState() =>
      _LedgerFilterBottomSheetState();
}

class _LedgerFilterBottomSheetState extends State<LedgerFilterBottomSheet> {
  final _dateFormat = DateFormat('dd MMM yyyy');
  late final TextEditingController _inventoryController;
  String? _category;
  String? _customer;
  String? _farm;
  String? _paymentMethod;
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _outstandingOnly = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _category = initial.category;
    _customer = initial.customer;
    _farm = initial.farm;
    _paymentMethod = initial.paymentMethod;
    _fromDate = initial.fromDate;
    _toDate = initial.toDate;
    _outstandingOnly = initial.outstandingOnly;
    _inventoryController = TextEditingController(
      text: initial.inventoryQuery ?? '',
    );
  }

  @override
  void dispose() {
    _inventoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    height: MediaQuery.of(context).size.height * 0.86,
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    child: Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFCBD5E1),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter transactions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Choose transaction details to narrow the list',
                      style: TextStyle(fontSize: 11, color: Color(0xFF7B8D99)),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
                tooltip: 'Close',
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            children: [
              _buildDropdown(
                label: 'Category',
                selected: _category,
                options: widget.categories,
                onChanged: (value) => setState(() => _category = value),
              ),
              if (widget.showCustomer) ...[
                const SizedBox(height: 12),
                _buildDropdown(
                  label: 'Customer',
                  selected: _customer,
                  options: widget.customers,
                  onChanged: (value) => setState(() => _customer = value),
                ),
              ],
              if (widget.showFarm) ...[
                const SizedBox(height: 12),
                _buildDropdown(
                  label: 'Farm',
                  selected: _farm,
                  options: widget.farms,
                  onChanged: (value) => setState(() => _farm = value),
                ),
              ],
              const SizedBox(height: 12),
              _buildDropdown(
                label: 'Payment method',
                selected: _paymentMethod,
                options: widget.paymentMethods,
                onChanged: (value) => setState(() => _paymentMethod = value),
              ),
              if (widget.showInventorySearch) ...[
                const SizedBox(height: 12),
                _buildLabeledField(
                  label: 'Inventory category or item',
                  child: TextField(
                    controller: _inventoryController,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1A1A2E),
                    ),
                    decoration: _fieldDecoration(
                      hintText: 'Search category or item description',
                      prefixIcon: const Icon(
                        Icons.inventory_2_outlined,
                        size: 18,
                        color: Color(0xFF7B8D99),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              _buildDateRangeSelector(),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE8ECF2)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SwitchListTile.adaptive(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  title: const Text(
                    'Outstanding only',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  subtitle: const Text(
                    'Show transactions with a balance due',
                    style: TextStyle(fontSize: 11, color: Color(0xFF7B8D99)),
                  ),
                  value: _outstandingOnly,
                  activeTrackColor: AppColors.primary,
                  onChanged: (value) =>
                      setState(() => _outstandingOnly = value),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      Navigator.of(context).pop(const LedgerFilterValues()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF5A6B7C),
                    side: const BorderSide(color: Color(0xFFE8ECF2)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _apply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Apply filters'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildDropdown({
    required String label,
    required String? selected,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    final availableOptions = {
      if (selected != null) selected,
      ...options,
    }.toList()..sort();
    return _buildLabeledField(
      label: label,
      child: DropdownButtonFormField<String>(
        initialValue: selected ?? '',
        style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
        decoration: _fieldDecoration(),
        items: [
          DropdownMenuItem(value: '', child: Text(_allLabel(label))),
          ...availableOptions.map(
            (option) => DropdownMenuItem(value: option, child: Text(option)),
          ),
        ],
        onChanged: (value) =>
            onChanged(value == null || value.isEmpty ? null : value),
      ),
    );
  }

  Widget _buildLabeledField({required String label, required Widget child}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InputfiledLableText(label),
          const SizedBox(height: 6),
          child,
        ],
      );

  InputDecoration _fieldDecoration({
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) => InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(color: Color(0xFFA0AAB4), fontSize: 12),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.primary),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFFE8ECF2)),
    ),
    filled: true,
    fillColor: Colors.white,
  );

  String _allLabel(String label) {
    switch (label) {
      case 'Category':
        return 'All categories';
      case 'Customer':
        return 'All customers';
      case 'Farm':
        return 'All farms';
      case 'Payment method':
        return 'All payment methods';
      default:
        return 'All';
    }
  }

  Widget _buildDateRangeSelector() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Date range'),
      const SizedBox(height: 6),
      Row(
        children: [
          Expanded(
            child: _buildDatePicker(
              label: 'From date',
              selectedDate: _fromDate,
              onPressed: () => _pickDate(isFromDate: true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildDatePicker(
              label: 'To date',
              selectedDate: _toDate,
              onPressed: () => _pickDate(isFromDate: false),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _buildDatePicker({
    required String label,
    required DateTime? selectedDate,
    required VoidCallback onPressed,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 6),
      InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: InputDecorator(
          decoration: _fieldDecoration(
            suffixIcon: const Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: Color(0xFF7B8D99),
            ),
          ),
          child: Text(
            selectedDate == null
                ? 'Select date'
                : _dateFormat.format(selectedDate),
            style: TextStyle(
              fontSize: 13,
              color: selectedDate == null
                  ? const Color(0xFFA0AAB4)
                  : const Color(0xFF1A1A2E),
            ),
          ),
        ),
      ),
    ],
  );

  Future<void> _pickDate({required bool isFromDate}) async {
    final now = DateTime.now();
    final firstDate = DateTime(2000);
    final lastDate = DateTime(now.year + 10, 12, 31);
    final currentDate = isFromDate ? _fromDate : _toDate;
    final fallbackDate = isFromDate ? _toDate : _fromDate;
    final requestedDate = currentDate ?? fallbackDate ?? now;
    final initialDate = requestedDate.isBefore(firstDate)
        ? firstDate
        : requestedDate.isAfter(lastDate)
        ? lastDate
        : requestedDate;
    final picked = await showDatePicker(
      context: context,
      firstDate: firstDate,
      lastDate: lastDate,
      initialDate: initialDate,
    );
    if (picked == null) return;
    setState(() {
      if (isFromDate) {
        _fromDate = picked;
        if (_toDate != null && _toDate!.isBefore(picked)) {
          _toDate = picked;
        }
      } else {
        _toDate = picked;
        if (_fromDate != null && _fromDate!.isAfter(picked)) {
          _fromDate = picked;
        }
      }
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      LedgerFilterValues(
        category: _category,
        customer: _customer,
        farm: _farm,
        paymentMethod: _paymentMethod,
        inventoryQuery: _inventoryController.text.trim().isEmpty
            ? null
            : _inventoryController.text.trim(),
        fromDate: _fromDate,
        toDate: _toDate,
        outstandingOnly: _outstandingOnly,
      ),
    );
  }
}
