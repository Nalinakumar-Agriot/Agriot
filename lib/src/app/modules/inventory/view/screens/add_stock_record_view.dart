import 'dart:io';
import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import '../../../../service/http/http_exception.dart' as app_http;
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../../core/quick_add_bottom_sheet.dart';
import '../../../../../core/quick_add_utils.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../controller/inventory_controller.dart';
import '../../model/inventory_model.dart';

class AddStockRecordView extends StatefulWidget {
  const AddStockRecordView({super.key});

  @override
  State<AddStockRecordView> createState() => _AddStockRecordViewState();
}

class _AddStockRecordViewState extends State<AddStockRecordView> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<InventoryController>();
  bool _isSubmitting = false;

  String _selectedCategory = 'Warehouse';
  String _selectedStatus = 'In Stock';
  bool _rentalAvailable = false;
  bool _recordAsExpense = false;
  int? _selectedVendorId;
  String? _selectedVendorLabel;
  String? _selectedFarm;

  // Edit mode: set when the screen is opened with an 'editItem' argument.
  InventoryItemModel? _editItem;
  bool get _isEditMode => _editItem != null;

  // Warehouse fields
  final _warehouseNameCtrl = TextEditingController();
  final _warehouseTypeCtrl = TextEditingController(text: 'Fertilizer');
  final _warehouseQtyCtrl = TextEditingController(text: '1');
  final _warehouseUnitCtrl = TextEditingController(text: 'Units');
  final _warehouseSafetyCtrl = TextEditingController(text: '5');
  final _warehousePriceCtrl = TextEditingController(text: '0.00');
  final _warehouseLocationCtrl = TextEditingController(text: 'Main Warehouse');

  // Machinery fields
  final _machineryNameCtrl = TextEditingController();
  final _machineryPlateCtrl = TextEditingController();
  final _machineryLocationCtrl = TextEditingController(text: 'Main Warehouse');
  final _machineryPriceCtrl = TextEditingController(text: '0.00');
  String? _machineryFuelType;
  DateTime? _machineryServiceDate;
  DateTime? _machineryPurchaseDate;
  DateTime? _machineryNextServiceDate;
  final _machineryRentalPriceCtrl = TextEditingController();
  String _machineryRentalUnit = 'Per Day';

  // Machinery document fields
  File? _insuranceFile;
  DateTime? _insuranceExpiry;
  File? _rcFile;
  DateTime? _rcExpiry;
  File? _pollutionFile;
  DateTime? _pollutionExpiry;

  // Tools fields
  final _toolNameCtrl = TextEditingController();
  final _toolLocationCtrl = TextEditingController(text: 'Main Warehouse');
  final _toolPriceCtrl = TextEditingController(text: '0.00');
  final _toolDescriptionCtrl = TextEditingController();
  DateTime? _toolServiceDate;
  DateTime? _toolPurchaseDate;
  final _toolRentalPriceCtrl = TextEditingController();
  String _toolRentalUnit = 'Per Day';

  static const _categories = ['Warehouse', 'Machinery & Fleet', 'Tools'];

  List<String> get _effectiveCategories {
    final apiCategories = _controller.categoryDisplayNames;
    if (apiCategories.isNotEmpty) return apiCategories;
    return _categories;
  }

  List<String> get _effectiveFarmNames => _controller.farmNames;

  static const _warehouseTypes = [
    'Seeds',
    'Fertilizer',
    'Pesticide',
    'Fuel',
    'Other',
  ];

  static const _warehouseUnits = [
    'Units',
    'Bags',
    'Kg',
    'Quintal',
    'Litres',
    'Tonnes',
    'Packs',
  ];

  static const _machineryStatuses = ['Operational', 'Maintenance', 'Idle'];

  static const _toolStatuses = ['Operational', 'Needs Repair'];

  static const _warehouseStatuses = ['In Stock', 'Low Stock', 'Out of Stock'];

  static const _fuelTypes = ['Diesel', 'Petrol', 'CNG', 'Electric'];

  static const _rentalUnits = [
    'Per Day',
    'Per Hour',
    'Per Acre',
    'Per Trip',
    'Per Month',
  ];

  static const _defaultLocations = [
    'Main Warehouse',
    'Field Storage',
    'Tool Shed',
    'Machinery Bay',
    'Other',
  ];

  List<String> get _currentStatuses {
    if (_selectedCategory == 'Warehouse') return _warehouseStatuses;
    if (_selectedCategory == 'Machinery & Fleet') return _machineryStatuses;
    return _toolStatuses;
  }

  List<String> get _effectiveLocations {
    final apiLocations = _controller.dropdownLocations;
    if (apiLocations.isNotEmpty) return apiLocations;
    return _defaultLocations;
  }

  List<String> get _effectiveTypes {
    final apiTypes = _controller.dropdownTypes;
    if (apiTypes.isNotEmpty) return apiTypes;
    return _warehouseTypes;
  }

  double get _totalPrice {
    final qty = double.tryParse(_warehouseQtyCtrl.text) ?? 0;
    final price = double.tryParse(_warehousePriceCtrl.text) ?? 0;
    return qty * price;
  }

  double get _purchaseTotal {
    if (_formLayout == 'warehouse') return _totalPrice;
    final price =
        double.tryParse(
          _formLayout == 'machinery'
              ? _machineryPriceCtrl.text
              : _toolPriceCtrl.text,
        ) ??
        0;
    return price;
  }

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is Map && args['editItem'] is InventoryItemModel) {
      _editItem = args['editItem'] as InventoryItemModel;
      _prefillFromItem(_editItem!);
      if (_editItem!.farm != null && _selectedFarm == null) {
        _controller.loadFarms().then((_) {
          if (!mounted) return;
          setState(() {
            _selectedFarm = _controller.farms
                .firstWhereOrNull((f) => f.id == _editItem!.farm)
                ?.landName;
          });
        });
      }
    }
    _warehouseQtyCtrl.addListener(_onQtyOrPriceChanged);
    _warehousePriceCtrl.addListener(_onQtyOrPriceChanged);
  }

  /// Mirrors website edit mapping (inventory.html openEditInventoryModal):
  /// maps a saved category back to the category selector value.
  String _mapEditCategory(String category) {
    if (category.contains('Vehicle') ||
        category.contains('Fleet') ||
        category == 'Vehicles & Fleet') {
      return 'Machinery';
    }
    if (category.contains('Tool') || category == 'Tool & Implements') {
      return 'Tools';
    }
    const stdWarehouseTypes = [
      'Seeds',
      'Fertilizer',
      'Pesticide',
      'Fuel',
      'Other',
    ];
    if (stdWarehouseTypes.contains(category)) return 'Warehouse';
    return category;
  }

  /// Resolves which form layout a category uses (website toggleFormFields parity).
  String _resolveLayout(String category) {
    if (category == 'Machinery' || category == 'Machinery & Fleet') {
      return 'machinery';
    }
    if (category == 'Tools') return 'tools';
    if (category == 'Warehouse') return 'warehouse';
    final found = _controller.dropdownCategories.firstWhereOrNull(
      (c) => c['name'] == category,
    );
    final layout = found?['layout_type'] as String?;
    if (layout == 'Machinery' ||
        layout == 'Vehicles' ||
        layout == 'Vehicle' ||
        layout == 'Machinery & Tools') {
      return 'machinery';
    }
    if (layout == 'Tools') return 'tools';
    if (layout == null) {
      final lc = category.toLowerCase();
      if (lc.contains('vehicle') ||
          lc.contains('fleet') ||
          lc.contains('machin') ||
          lc.contains('tractor') ||
          lc.contains('truck')) {
        return 'machinery';
      }
      if (lc.contains('tool') ||
          lc.contains('implement') ||
          lc.contains('equip') ||
          lc.contains('attachment')) {
        return 'tools';
      }
    }
    return 'warehouse';
  }

  String get _formLayout => _resolveLayout(_selectedCategory);

  static DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value.split('T').first);
  }

  /// Prefills every form field from an existing item (website edit modal parity).
  void _prefillFromItem(InventoryItemModel item) {
    final mapped = _mapEditCategory(item.category);
    final layout = _resolveLayout(mapped);
    _selectedStatus = item.status.isNotEmpty
        ? item.status
        : (layout == 'warehouse' ? 'In Stock' : 'Operational');
    _rentalAvailable = item.rentalAvailable;
    _selectedFarm = _controller.farms
        .firstWhereOrNull((f) => f.id == item.farm)
        ?.landName;

    if (layout == 'machinery') {
      _selectedCategory = mapped;
      _machineryNameCtrl.text = item.itemName;
      _machineryPlateCtrl.text = item.licensePlate ?? '';
      _machineryLocationCtrl.text = item.location;
      _machineryPriceCtrl.text = item.unitPrice;
      _machineryFuelType = item.fuelType;
      _machineryServiceDate = _parseDate(item.lastServiceDate);
      _machineryPurchaseDate = _parseDate(item.purchaseDate);
      _machineryNextServiceDate = _parseDate(item.nextServiceDate);
      _machineryRentalPriceCtrl.text = item.rentalPrice ?? '';
      if (item.rentalUnit != null && item.rentalUnit!.isNotEmpty) {
        _machineryRentalUnit = item.rentalUnit!;
      }
      _insuranceExpiry = _parseDate(item.insuranceExpiry);
      _rcExpiry = _parseDate(item.rcExpiry);
      _pollutionExpiry = _parseDate(item.pollutionExpiry);
    } else if (layout == 'tools') {
      _selectedCategory = mapped;
      _toolNameCtrl.text = item.itemName;
      _toolLocationCtrl.text = item.location;
      _toolPriceCtrl.text = item.unitPrice;
      _toolDescriptionCtrl.text = item.description ?? '';
      _toolServiceDate = _parseDate(item.lastServiceDate);
      _toolPurchaseDate = _parseDate(item.purchaseDate);
      _toolRentalPriceCtrl.text = item.rentalPrice ?? '';
      if (item.rentalUnit != null && item.rentalUnit!.isNotEmpty) {
        _toolRentalUnit = item.rentalUnit!;
      }
    } else {
      _selectedCategory = 'Warehouse';
      _warehouseNameCtrl.text = item.itemName;
      _warehouseTypeCtrl.text = item.category;
      _warehouseQtyCtrl.text = item.quantity.toString();
      _warehouseUnitCtrl.text = item.unit;
      _warehouseSafetyCtrl.text = item.safetyStock.toString();
      _warehousePriceCtrl.text = item.unitPrice;
      _warehouseLocationCtrl.text = item.location;
    }
  }

  void _onQtyOrPriceChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _warehouseQtyCtrl.removeListener(_onQtyOrPriceChanged);
    _warehousePriceCtrl.removeListener(_onQtyOrPriceChanged);
    _warehouseNameCtrl.dispose();
    _warehouseTypeCtrl.dispose();
    _warehouseQtyCtrl.dispose();
    _warehouseUnitCtrl.dispose();
    _warehouseSafetyCtrl.dispose();
    _warehousePriceCtrl.dispose();
    _warehouseLocationCtrl.dispose();
    _machineryNameCtrl.dispose();
    _machineryPlateCtrl.dispose();
    _machineryLocationCtrl.dispose();
    _machineryPriceCtrl.dispose();
    _machineryRentalPriceCtrl.dispose();
    _toolNameCtrl.dispose();
    _toolLocationCtrl.dispose();
    _toolPriceCtrl.dispose();
    _toolDescriptionCtrl.dispose();
    _toolRentalPriceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: CustomAppBar(
      titleText: _isEditMode ? 'Edit Inventory' : 'Add Inventory',
    ),
    body: Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategorySelector(),
                  const SizedBox(height: 8),
                  if (_formLayout == 'warehouse') ...[
                    _buildWarehouseForm(),
                  ] else if (_formLayout == 'machinery') ...[
                    _buildMachineryForm(),
                  ] else ...[
                    _buildToolsForm(),
                  ],
                  const SizedBox(height: 8),
                  if (!_isEditMode) _buildVendorExpenseSection(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          _buildActionButtons(),
        ],
      ),
    ),
  );

  Widget _buildCategorySelector() => _buildSectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelWithQuickAdd(
          'Inventory Category',
          () => _showQuickAddDialog('category'),
        ),
        const SizedBox(height: 6),
        _buildDropdown<String>(
          value: _selectedCategory,
          items: _effectiveCategories,
          onChanged: (v) {
            if (v != null) {
              setState(() {
                _selectedCategory = v;
                _selectedStatus = _currentStatuses.first;
              });
            }
          },
        ),
        const SizedBox(height: 8),
        const InputfiledLableText('Farm (Optional)'),
        const SizedBox(height: 6),
        _buildDropdown<String>(
          value: _selectedFarm,
          items: _effectiveFarmNames,
          hint: 'Select Farm',
          onChanged: (v) => setState(() => _selectedFarm = v),
        ),
      ],
    ),
  );

  Widget _buildWarehouseForm() => Column(
    children: [
      _buildSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabelWithQuickAdd(
                        'Inventory Type',
                        () => _showQuickAddDialog('type'),
                      ),
                      const SizedBox(height: 6),
                      _buildDropdown<String>(
                        value: _warehouseTypeCtrl.text,
                        items: _effectiveTypes,
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _warehouseTypeCtrl.text = v);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Name ', isRequired: true),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _warehouseNameCtrl,
                        hint: 'e.g. Urea 46% N',
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Name is required';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabelWithQuickAdd(
                        'Unit',
                        () => _showQuickAddDialog('unit'),
                      ),
                      const SizedBox(height: 6),
                      _buildDropdown<String>(
                        value: _warehouseUnitCtrl.text,
                        items: _effectiveUnits,
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _warehouseUnitCtrl.text = v);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Qty ', isRequired: true),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _warehouseQtyCtrl,
                        hint: '1',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Qty is required';
                          }
                          final n = int.tryParse(v.trim());
                          if (n == null || n < 0) {
                            return 'Enter a valid quantity';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Safety Stock'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _warehouseSafetyCtrl,
                        hint: '5',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v != null && v.trim().isNotEmpty) {
                            final n = int.tryParse(v.trim());
                            if (n == null || n < 0) {
                              return 'Enter a valid number';
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Unit Price (₹)'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _warehousePriceCtrl,
                        hint: '0.00',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v != null && v.trim().isNotEmpty) {
                            final n = double.tryParse(v.trim());
                            if (n == null || n < 0) {
                              return 'Enter a valid price';
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const InputfiledLableText('Total Price (₹)'),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4F8),
                border: Border.all(color: const Color(0xFFE0E0E0)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '₹${_totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF006948),
                ),
              ),
            ),
            const SizedBox(height: 8),
            _buildLabelWithQuickAdd(
              'Storage Location',
              () => _showQuickAddDialog('location'),
            ),
            const SizedBox(height: 6),
            _buildDropdown<String>(
              value: _warehouseLocationCtrl.text,
              items: _effectiveLocations,
              onChanged: (v) {
                if (v != null) setState(() => _warehouseLocationCtrl.text = v);
              },
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildVendorExpenseSection() => _buildSectionCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelWithQuickAdd(
          'Vendor (Optional)',
          () => _showQuickAddDialog('vendor'),
        ),
        const SizedBox(height: 6),
        _buildDropdown<String>(
          value: _selectedVendorLabel,
          items: _controller.dropdownVendors
              .map((vendor) {
                final business = '${vendor['business_name'] ?? ''}'.trim();
                final name = '${vendor['vendor_name'] ?? ''}'.trim();
                return business.isEmpty || business == name
                    ? name
                    : '$name ($business)';
              })
              .where((name) => name.isNotEmpty)
              .toList(),
          hint: 'Select Vendor',
          onChanged: (value) {
            final vendor = _controller.dropdownVendors.firstWhereOrNull((item) {
              final business = '${item['business_name'] ?? ''}'.trim();
              final name = '${item['vendor_name'] ?? ''}'.trim();
              final label = business.isEmpty || business == name
                  ? name
                  : '$name ($business)';
              return label == value;
            });
            setState(() {
              _selectedVendorLabel = value;
              _selectedVendorId = (vendor?['id'] as num?)?.toInt();
            });
          },
          validator: (_) => null,
        ),
        const SizedBox(height: 12),
        Material(
          color: Colors.transparent,
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Record in Expenses',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            subtitle: Text(
              'Automatically add the purchase amount '
              '(₹${_purchaseTotal.toStringAsFixed(2)}) to Expenses.',
              style: const TextStyle(fontSize: 10),
            ),
            value: _recordAsExpense,
            onChanged: (value) => setState(() => _recordAsExpense = value),
            activeThumbColor: AppColors.primary,
          ),
        ),
      ],
    ),
  );

  List<String> get _effectiveUnits {
    final apiUnits = _controller.dropdownUnits;
    if (apiUnits.isNotEmpty) return apiUnits;
    return _warehouseUnits;
  }

  List<String> get _effectiveRentalUnits {
    final apiUnits = _controller.dropdownUnits;
    final all = [..._rentalUnits];
    for (final u in apiUnits) {
      if (!all.contains(u)) all.add(u);
    }
    return all;
  }

  Widget _buildMachineryForm() => Column(
    children: [
      _buildSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const InputfiledLableText('Machine Name ', isRequired: true),
            const SizedBox(height: 6),
            _buildTextField(
              controller: _machineryNameCtrl,
              hint: 'e.g. John Deere Tractor, Mahindra Bolero',
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Machine name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Number Plate'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _machineryPlateCtrl,
                        hint: 'e.g. HR-26-CH-9130',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Fuel Type'),
                      const SizedBox(height: 6),
                      _buildDropdown<String>(
                        value: _machineryFuelType,
                        items: _fuelTypes,
                        hint: 'Select Fuel Type',
                        onChanged: (v) =>
                            setState(() => _machineryFuelType = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Last Service Date'),
                      const SizedBox(height: 6),
                      _buildDatePicker(
                        date: _machineryServiceDate,
                        onTap: (date) =>
                            setState(() => _machineryServiceDate = date),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Date of Purchase'),
                      const SizedBox(height: 6),
                      _buildDatePicker(
                        date: _machineryPurchaseDate,
                        onTap: (date) =>
                            setState(() => _machineryPurchaseDate = date),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Next Service Date'),
                      const SizedBox(height: 6),
                      _buildDatePicker(
                        date: _machineryNextServiceDate,
                        onTap: (date) =>
                            setState(() => _machineryNextServiceDate = date),
                        lastDate: DateTime(2040),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Machine Price (₹)'),
                      const SizedBox(height: 6),
                      _buildTextField(
                        controller: _machineryPriceCtrl,
                        hint: '0.00',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v != null && v.trim().isNotEmpty) {
                            final n = double.tryParse(v.trim());
                            if (n == null || n < 0) {
                              return 'Enter a valid price';
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Storage Location',
                  () => _showQuickAddDialog('location'),
                ),
                const SizedBox(height: 6),
                _buildDropdown<String>(
                  value: _machineryLocationCtrl.text,
                  items: _effectiveLocations,
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _machineryLocationCtrl.text = v);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('Status'),
                const SizedBox(height: 6),
                _buildDropdown<String>(
                  value: _selectedStatus,
                  items: _currentStatuses,
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedStatus = v);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildRentalSwitch(),
            if (_rentalAvailable) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const InputfiledLableText(
                          'Rental Price (₹) ',
                          isRequired: true,
                        ),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: _machineryRentalPriceCtrl,
                          hint: '0.00',
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (_rentalAvailable) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Rental price is required';
                              }
                              final n = double.tryParse(v.trim());
                              if (n == null || n <= 0) {
                                return 'Enter a valid rental price';
                              }
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const InputfiledLableText('Rental Unit'),
                        const SizedBox(height: 6),
                        _buildDropdown<String>(
                          value: _machineryRentalUnit,
                          items: _effectiveRentalUnits,
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _machineryRentalUnit = v);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            const InputfiledLableText('Documents'),
            const SizedBox(height: 8),
            _buildDocumentUploadRow(
              label: 'Insurance',
              file: _insuranceFile,
              expiry: _insuranceExpiry,
              existingUrl: _editItem?.insuranceFile,
              onPickFile: (file) => setState(() => _insuranceFile = file),
              onPickExpiry: (date) => setState(() => _insuranceExpiry = date),
              onClear: () => setState(() {
                _insuranceFile = null;
                _insuranceExpiry = null;
              }),
            ),
            const SizedBox(height: 8),
            _buildDocumentUploadRow(
              label: 'RC',
              file: _rcFile,
              expiry: _rcExpiry,
              existingUrl: _editItem?.rcFile,
              onPickFile: (file) => setState(() => _rcFile = file),
              onPickExpiry: (date) => setState(() => _rcExpiry = date),
              onClear: () => setState(() {
                _rcFile = null;
                _rcExpiry = null;
              }),
            ),
            const SizedBox(height: 8),
            _buildDocumentUploadRow(
              label: 'Pollution',
              file: _pollutionFile,
              expiry: _pollutionExpiry,
              existingUrl: _editItem?.pollutionFile,
              onPickFile: (file) => setState(() => _pollutionFile = file),
              onPickExpiry: (date) => setState(() => _pollutionExpiry = date),
              onClear: () => setState(() {
                _pollutionFile = null;
                _pollutionExpiry = null;
              }),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildToolsForm() => Column(
    children: [
      _buildSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const InputfiledLableText('Tool Name ', isRequired: true),
            const SizedBox(height: 6),
            _buildTextField(
              controller: _toolNameCtrl,
              hint: 'e.g. Power Tiller, Rotavator',
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Tool name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Last Service Date'),
                      const SizedBox(height: 6),
                      _buildDatePicker(
                        date: _toolServiceDate,
                        onTap: (date) =>
                            setState(() => _toolServiceDate = date),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputfiledLableText('Date of Purchase'),
                      const SizedBox(height: 6),
                      _buildDatePicker(
                        date: _toolPurchaseDate,
                        onTap: (date) =>
                            setState(() => _toolPurchaseDate = date),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const InputfiledLableText('Tool Price (₹)'),
            const SizedBox(height: 6),
            _buildTextField(
              controller: _toolPriceCtrl,
              hint: '0.00',
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v != null && v.trim().isNotEmpty) {
                  final n = double.tryParse(v.trim());
                  if (n == null || n < 0) return 'Enter a valid price';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            const InputfiledLableText('Description'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _toolDescriptionCtrl,
              maxLines: 2,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF262D4A),
              ),
              decoration: InputDecoration(
                hintText: 'Enter tool description or notes...',
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFBBBBBB),
                ),
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                isDense: true,
              ),
            ),
            const SizedBox(height: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Storage Location',
                  () => _showQuickAddDialog('location'),
                ),
                const SizedBox(height: 6),
                _buildDropdown<String>(
                  value: _toolLocationCtrl.text,
                  items: _effectiveLocations,
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _toolLocationCtrl.text = v);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('Status'),
                const SizedBox(height: 6),
                _buildDropdown<String>(
                  value: _selectedStatus,
                  items: _currentStatuses,
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedStatus = v);
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildRentalSwitch(),
            if (_rentalAvailable) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const InputfiledLableText(
                          'Rental Price (₹) ',
                          isRequired: true,
                        ),
                        const SizedBox(height: 6),
                        _buildTextField(
                          controller: _toolRentalPriceCtrl,
                          hint: '0.00',
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (_rentalAvailable) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Rental price is required';
                              }
                              final n = double.tryParse(v.trim());
                              if (n == null || n <= 0) {
                                return 'Enter a valid rental price';
                              }
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const InputfiledLableText('Rental Unit'),
                        const SizedBox(height: 6),
                        _buildDropdown<String>(
                          value: _toolRentalUnit,
                          items: _effectiveRentalUnits,
                          onChanged: (v) {
                            if (v != null) setState(() => _toolRentalUnit = v);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ],
  );

  Widget _buildDocumentUploadRow({
    required String label,
    required File? file,
    required DateTime? expiry,
    String? existingUrl,
    required ValueChanged<File> onPickFile,
    required ValueChanged<DateTime> onPickExpiry,
    required VoidCallback onClear,
  }) {
    final expiryCtrl = TextEditingController(
      text: expiry != null ? DateFormat('dd-MM-yyyy').format(expiry) : '',
    );
    final existingName =
        (file == null && existingUrl != null && existingUrl.isNotEmpty)
        ? p.basename(Uri.tryParse(existingUrl)?.path ?? existingUrl)
        : null;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.description_outlined,
                size: 18,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF262D4A),
                ),
              ),
              const Spacer(),
              if (file != null) ...[
                Text(
                  p.basename(file.path),
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: onClear,
                  child: const Icon(
                    Icons.close,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                ),
              ] else if (existingName != null) ...[
                Flexible(
                  child: Text(
                    'Current: $existingName',
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    final result = await FilePicker.platform.pickFiles(
                      type: FileType.any,
                    );
                    if (result != null && result.files.first.path != null) {
                      onPickFile(File(result.files.first.path!));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: file != null
                            ? AppColors.primary
                            : const Color(0xFFE0E0E0),
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          file != null ? Icons.check_circle : Icons.upload_file,
                          size: 16,
                          color: file != null ? AppColors.primary : Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          file != null ? 'File selected' : 'Choose file',
                          style: TextStyle(
                            fontSize: 12,
                            color: file != null
                                ? AppColors.primary
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate:
                          expiry ??
                          DateTime.now().add(const Duration(days: 365)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2040),
                    );
                    if (picked != null) onPickExpiry(picked);
                  },
                  child: AbsorbPointer(
                    child: TextFormField(
                      controller: expiryCtrl,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        hintText: 'Expiry date',
                        hintStyle: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFBBBBBB),
                        ),
                        prefixIcon: const Icon(Icons.calendar_today, size: 14),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 30,
                          minHeight: 0,
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E0E0),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E0E0),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRentalSwitch() => Row(
    children: [
      Switch(
        value: _rentalAvailable,
        onChanged: (v) => setState(() => _rentalAvailable = v),
        activeThumbColor: const Color(0xFF10B981),
      ),
      const SizedBox(width: 8),
      const Text(
        'Available for Rental / Rent out',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF262D4A),
        ),
      ),
    ],
  );

  Widget _buildSectionCard({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: child,
  );

  Widget _buildLabelWithQuickAdd(String text, VoidCallback onQuickAdd) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      InputfiledLableText(text),
      GestureDetector(
        onTap: onQuickAdd,
        child: const Text(
          '+ Quick Add',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFFF69C55),
          ),
        ),
      ),
    ],
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
    validator: validator,
    style: const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Color(0xFF262D4A),
    ),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBBBBBB)),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      isDense: true,
    ),
  );

  Widget _buildDropdown<T>({
    required T? value,
    required List<T> items,
    String? hint,
    ValueChanged<T?>? onChanged,
    String? Function(T?)? validator,
  }) {
    final seen = <T>{};
    final uniqueItems = [
      for (final item in items)
        if (seen.add(item)) item,
    ];
    // Keep the current value visible even when it is missing from the API
    // list (e.g. editing an item whose category/location was added by hand).
    if (value != null && !uniqueItems.contains(value)) {
      uniqueItems.add(value);
    }
    return SearchableDropdown<T>(
      value: value,
      validator: validator,
      hint: hint != null
          ? Text(
              hint,
              style: const TextStyle(fontSize: 12, color: Color(0xFFBBBBBB)),
            )
          : null,
      items: uniqueItems
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(
                e.toString(),
                style: const TextStyle(fontSize: 12, color: Color(0xFF262D4A)),
              ),
            ),
          )
          .toList(),
      displayItem: (e) => e.toString(),
      onChanged: onChanged,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        isDense: true,
      ),
    );
  }

  Widget _buildDatePicker({
    required DateTime? date,
    required ValueChanged<DateTime> onTap,
    DateTime? firstDate,
    DateTime? lastDate,
  }) => InkWell(
    onTap: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: date ?? DateTime.now(),
        firstDate: firstDate ?? DateTime(2020),
        lastDate: lastDate ?? DateTime.now(),
      );
      if (picked != null) onTap(picked);
    },
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today, size: 16, color: Colors.grey[500]),
          const SizedBox(width: 10),
          Text(
            date != null ? DateFormat('dd-MM-yyyy').format(date) : 'dd-mm-yyyy',
            style: TextStyle(
              fontSize: 13,
              color: date != null
                  ? const Color(0xFF262D4A)
                  : const Color(0xFFBBBBBB),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildActionButtons() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: _isSubmitting ? null : () => Get.back(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFD0D5DD)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  foregroundColor: const Color(0xFF5A6B7C),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isEditMode
                                ? Icons.save_outlined
                                : Icons.check_circle,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(_isEditMode ? 'Save Changes' : 'Save Item'),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _showQuickAddDialog(String type) {
    final title = type == 'location'
        ? 'Location'
        : type == 'category'
        ? 'Category'
        : type == 'unit'
        ? 'Unit'
        : type == 'vendor'
        ? 'Vendor'
        : 'Inventory Type';
    final hint = type == 'location'
        ? 'Warehouse B, Tool Shed 3'
        : type == 'category'
        ? 'Organic Seeds'
        : type == 'unit'
        ? 'Bags, Kg, Litres'
        : type == 'vendor'
        ? 'Vendor name'
        : 'Herbicide, Feed';
    final items = type == 'location'
        ? _controller.dropdownLocations
        : type == 'type'
        ? _controller.dropdownTypes
        : type == 'unit'
        ? _effectiveUnits
        : type == 'vendor'
        ? _controller.dropdownVendors
              .map((vendor) => '${vendor['vendor_name'] ?? ''}'.trim())
              .where((name) => name.isNotEmpty)
              .toList()
        : _controller.categoryDisplayNames;

    showQuickAddBottomSheet(
      title: title,
      hint: hint,
      existingItems: items,
      onSubmit: (name) async {
        if (type == 'location') {
          final result = await _controller.quickAddLocation(name);
          if (result != null) {
            setState(() => _warehouseLocationCtrl.text = result);
            return result;
          }
        } else if (type == 'type') {
          final result = await _controller.quickAddInventoryType(name);
          if (result != null) {
            setState(() => _warehouseTypeCtrl.text = result);
            return result;
          }
        } else if (type == 'unit') {
          final result = await _controller.quickAddUnit(name);
          if (result != null) {
            setState(() => _warehouseUnitCtrl.text = result);
            return result;
          }
        } else if (type == 'vendor') {
          final result = await _controller.quickAddVendor(name);
          if (result != null) {
            final vendorName = '${result['vendor_name'] ?? name}';
            setState(() {
              _selectedVendorId = (result['id'] as num?)?.toInt();
              _selectedVendorLabel = vendorName;
            });
            return vendorName;
          }
        }
        return null;
      },
      showCategoryLayout: type == 'category',
      onSubmitWithLayout: type == 'category'
          ? (name, layout) async {
              final result = await _controller.quickAddCategory(
                name,
                layoutType: layout,
              );
              if (result != null) {
                setState(() => _selectedCategory = result);
                return result;
              }
              return null;
            }
          : null,
      onSelect: (name) async {
        if (type == 'location') {
          setState(() => _warehouseLocationCtrl.text = name);
        } else if (type == 'type') {
          setState(() => _warehouseTypeCtrl.text = name);
        } else if (type == 'unit') {
          setState(() => _warehouseUnitCtrl.text = name);
        } else if (type == 'vendor') {
          final vendor = _controller.dropdownVendors.firstWhereOrNull((item) {
            final vendorName = '${item['vendor_name'] ?? ''}'.trim();
            return normalizeQuickAddName(vendorName) ==
                normalizeQuickAddName(name);
          });
          if (vendor == null) return null;
          final business = '${vendor['business_name'] ?? ''}'.trim();
          final vendorName = '${vendor['vendor_name'] ?? ''}'.trim();
          final label = business.isEmpty || business == vendorName
              ? vendorName
              : '$vendorName ($business)';
          setState(() {
            _selectedVendorLabel = label;
            _selectedVendorId = (vendor['id'] as num?)?.toInt();
          });
          return label;
        } else if (type == 'category') {
          setState(() => _selectedCategory = name);
        }
        return name;
      },
    );
  }

  Future<void> _submit() async {
    // Validate all form fields
    if (!_formKey.currentState!.validate()) {
      _showError('Please fix the errors below');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      InventoryItemModel item;

      // Map display category to API category value (matches web behavior)
      final apiCategory = _controller.getCategoryValue(
        _selectedCategory,
        inventoryType: _selectedCategory == 'Warehouse'
            ? _warehouseTypeCtrl.text
            : null,
      );
      final farmId = _isEditMode && _selectedFarm == null
          ? _editItem!.farm
          : _controller.getFarmId(_selectedFarm);

      if (_formLayout == 'warehouse') {
        final qty = int.tryParse(_warehouseQtyCtrl.text) ?? 0;
        final safety = int.tryParse(_warehouseSafetyCtrl.text) ?? 0;
        item = InventoryItemModel(
          itemName: _warehouseNameCtrl.text.trim(),
          category: apiCategory,
          quantity: qty,
          unit: _warehouseUnitCtrl.text,
          status: _selectedStatus,
          safetyStock: safety,
          location: _warehouseLocationCtrl.text,
          unitPrice: _warehousePriceCtrl.text,
          totalPrice:
              qty * (double.tryParse(_warehousePriceCtrl.text.trim()) ?? 0),
          rentalAvailable: _isEditMode ? _editItem!.rentalAvailable : false,
          description: _isEditMode ? _editItem!.description : null,
          farm: farmId,
          createdAt: DateTime.now().toIso8601String(),
        );
      } else if (_formLayout == 'machinery') {
        item = InventoryItemModel(
          itemName: _machineryNameCtrl.text.trim(),
          category: apiCategory,
          quantity: _isEditMode ? _editItem!.quantity : 1,
          unit: _isEditMode ? _editItem!.unit : 'Units',
          status: _selectedStatus,
          safetyStock: _isEditMode ? _editItem!.safetyStock : 1,
          location: _machineryLocationCtrl.text,
          description: _isEditMode ? _editItem!.description : null,
          licensePlate: _machineryPlateCtrl.text.isNotEmpty
              ? _machineryPlateCtrl.text
              : null,
          fuelType: _machineryFuelType,
          lastServiceDate: _machineryServiceDate
              ?.toIso8601String()
              .split('T')
              .first,
          purchaseDate: _machineryPurchaseDate
              ?.toIso8601String()
              .split('T')
              .first,
          nextServiceDate: _machineryNextServiceDate
              ?.toIso8601String()
              .split('T')
              .first,
          unitPrice: _machineryPriceCtrl.text,
          totalPrice:
              (_isEditMode ? _editItem!.quantity : 1) *
              (double.tryParse(_machineryPriceCtrl.text.trim()) ?? 0),
          rentalAvailable: _rentalAvailable,
          rentalPrice: _rentalAvailable ? _machineryRentalPriceCtrl.text : null,
          rentalUnit: _rentalAvailable ? _machineryRentalUnit : null,
          insuranceExpiry: _insuranceExpiry?.toIso8601String().split('T').first,
          rcExpiry: _rcExpiry?.toIso8601String().split('T').first,
          pollutionExpiry: _pollutionExpiry?.toIso8601String().split('T').first,
          farm: farmId,
          createdAt: DateTime.now().toIso8601String(),
        );
      } else {
        item = InventoryItemModel(
          itemName: _toolNameCtrl.text.trim(),
          category: apiCategory,
          quantity: _isEditMode ? _editItem!.quantity : 1,
          unit: _isEditMode ? _editItem!.unit : 'Units',
          status: _selectedStatus,
          safetyStock: _isEditMode ? _editItem!.safetyStock : 1,
          location: _toolLocationCtrl.text,
          lastServiceDate: _toolServiceDate?.toIso8601String().split('T').first,
          purchaseDate: _toolPurchaseDate?.toIso8601String().split('T').first,
          description: _toolDescriptionCtrl.text.isNotEmpty
              ? _toolDescriptionCtrl.text
              : null,
          unitPrice: _toolPriceCtrl.text,
          totalPrice:
              (_isEditMode ? _editItem!.quantity : 1) *
              (double.tryParse(_toolPriceCtrl.text.trim()) ?? 0),
          rentalAvailable: _rentalAvailable,
          rentalPrice: _rentalAvailable ? _toolRentalPriceCtrl.text : null,
          rentalUnit: _rentalAvailable ? _toolRentalUnit : null,
          farm: farmId,
          createdAt: DateTime.now().toIso8601String(),
        );
      }

      // Build fields map for multipart upload
      final fields = item.toJson().map(
        (k, v) => MapEntry(k, v?.toString() ?? ''),
      );
      if (!_isEditMode) {
        fields['record_as_expense'] = _recordAsExpense.toString();
        if (_selectedVendorId != null) {
          fields['vendor_id'] = _selectedVendorId.toString();
        }
      }

      // Build files map
      final files = <String, http.MultipartFile>{};
      if (_insuranceFile != null) {
        files['insurance_file'] = await http.MultipartFile.fromPath(
          'insurance_file',
          _insuranceFile!.path,
        );
      }
      if (_rcFile != null) {
        files['rc_file'] = await http.MultipartFile.fromPath(
          'rc_file',
          _rcFile!.path,
        );
      }
      if (_pollutionFile != null) {
        files['pollution_file'] = await http.MultipartFile.fromPath(
          'pollution_file',
          _pollutionFile!.path,
        );
      }

      if (_isEditMode) {
        await _controller.updateItemWithFiles(
          id: _editItem!.id,
          fields: fields,
          files: files,
        );
      } else {
        await _controller.addItemWithFiles(fields: fields, files: files);
      }

      if (mounted) {
        Get.back();
        Get.snackbar(
          'Success',
          _isEditMode ? 'Stock record updated' : 'Stock record added',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on app_http.HttpException catch (error) {
      var message = error.message;
      if (error.statusCode == 413) {
        message =
            'The selected image or document is too large. Please choose a smaller file and try again.';
      } else if (error.statusCode != null &&
          error.statusCode! >= 500 &&
          (message ==
                  'The server could not complete the request. Please try again later.' ||
              message.toLowerCase().contains('internal server error'))) {
        message =
            'Unable to save this stock record. Try a smaller image or document, or try again later.';
      }
      _showError(message);
    } catch (e) {
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
