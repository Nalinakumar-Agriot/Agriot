import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../core/app_colors.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../../forming/model/crop_split_model.dart';
import '../../../manager/model/staff_model.dart';
import '../../model/farm_model.dart';

class TaskFilterValues {
  final DateTime? fromDate;
  final DateTime? toDate;
  final int? employeeId;
  final int? farmId;
  final int? cropSplitId;
  final String taskType;

  const TaskFilterValues({
    this.fromDate,
    this.toDate,
    this.employeeId,
    this.farmId,
    this.cropSplitId,
    this.taskType = 'all',
  });
}

class TaskFilterBottomSheet extends StatefulWidget {
  final List<StaffModel> employees;
  final List<FarmModel> farms;
  final String employeeLoadError;
  final String farmLoadError;
  final TaskFilterValues initial;
  final Future<List<CropSplitModel>> Function(int farmId) loadCropOptions;

  const TaskFilterBottomSheet({
    super.key,
    required this.employees,
    required this.farms,
    this.employeeLoadError = '',
    this.farmLoadError = '',
    required this.initial,
    required this.loadCropOptions,
  });

  static Future<TaskFilterValues?> show({
    required BuildContext context,
    required List<StaffModel> employees,
    required List<FarmModel> farms,
    String employeeLoadError = '',
    String farmLoadError = '',
    required TaskFilterValues initial,
    required Future<List<CropSplitModel>> Function(int farmId) loadCropOptions,
  }) => showModalBottomSheet<TaskFilterValues>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => TaskFilterBottomSheet(
      employees: employees,
      farms: farms,
      employeeLoadError: employeeLoadError,
      farmLoadError: farmLoadError,
      initial: initial,
      loadCropOptions: loadCropOptions,
    ),
  );

  @override
  State<TaskFilterBottomSheet> createState() => _TaskFilterBottomSheetState();
}

class _TaskFilterBottomSheetState extends State<TaskFilterBottomSheet> {
  final _dateFormat = DateFormat('dd MMM yyyy');
  DateTime? _fromDate;
  DateTime? _toDate;
  int? _employeeId;
  int? _farmId;
  int? _cropSplitId;
  String _taskType = 'all';
  List<CropSplitModel> _cropOptions = [];
  bool _isLoadingCrops = false;
  String? _cropLoadError;

  @override
  void initState() {
    super.initState();
    _fromDate = widget.initial.fromDate;
    _toDate = widget.initial.toDate;
    _employeeId =
        widget.employees.any(
          (employee) => employee.id == widget.initial.employeeId,
        )
        ? widget.initial.employeeId
        : null;
    _farmId = widget.farms.any((farm) => farm.id == widget.initial.farmId)
        ? widget.initial.farmId
        : null;
    _taskType = widget.initial.taskType;
    if (_taskType == 'other') {
      _farmId = null;
      _cropSplitId = null;
    } else {
      _cropSplitId = _farmId == null ? null : widget.initial.cropSplitId;
    }
    if (_farmId != null && _taskType != 'other') {
      _loadCropOptions(_farmId!);
    }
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
                  Icons.filter_alt_rounded,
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
                      'Filter tasks',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Choose the task details to narrow the list',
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
              _buildDateFilters(),
              const SizedBox(height: 14),
              _buildEmployeeFilter(),
              const SizedBox(height: 14),
              _buildFarmFilter(),
              const SizedBox(height: 14),
              _buildCropFilter(),
              const SizedBox(height: 14),
              _buildTaskTypeFilter(),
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
                      Navigator.of(context).pop(const TaskFilterValues()),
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

  Widget _buildDateFilters() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Date range'),
      const SizedBox(height: 6),
      Row(
        children: [
          Expanded(
            child: _buildDatePicker(
              label: 'From date',
              date: _fromDate,
              onPressed: () => _pickDate(isFromDate: true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildDatePicker(
              label: 'To date',
              date: _toDate,
              onPressed: () => _pickDate(isFromDate: false),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _buildDatePicker({
    required String label,
    required DateTime? date,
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
            date == null ? 'Select date' : _dateFormat.format(date),
            style: TextStyle(
              fontSize: 13,
              color: date == null
                  ? const Color(0xFFA0AAB4)
                  : const Color(0xFF1A1A2E),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _buildEmployeeFilter() => _buildLabeledField(
    label: 'Employee',
    child: DropdownButtonFormField<int>(
      initialValue: _employeeId ?? 0,
      style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
      decoration: _fieldDecoration(
        helperText: widget.employeeLoadError.isEmpty
            ? null
            : widget.employeeLoadError,
      ),
      items: [
        const DropdownMenuItem(value: 0, child: Text('All employees')),
        ...widget.employees.map(
          (employee) =>
              DropdownMenuItem(value: employee.id, child: Text(employee.name)),
        ),
      ],
      onChanged: (value) => setState(
        () => _employeeId = value == null || value == 0 ? null : value,
      ),
    ),
  );

  Widget _buildFarmFilter() => _buildLabeledField(
    label: 'Farm',
    child: DropdownButtonFormField<int>(
      key: ValueKey(_farmId ?? 0),
      initialValue: _farmId ?? 0,
      style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
      decoration: _fieldDecoration(
        helperText: widget.farmLoadError.isEmpty ? null : widget.farmLoadError,
      ),
      items: [
        const DropdownMenuItem(value: 0, child: Text('All farms')),
        ...widget.farms.map(
          (farm) =>
              DropdownMenuItem(value: farm.id, child: Text(farm.landName)),
        ),
      ],
      onChanged: _taskType == 'other' ? null : _onFarmChanged,
    ),
  );

  Widget _buildCropFilter() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const InputfiledLableText('Crop'),
      const SizedBox(height: 6),
      DropdownButtonFormField<int>(
        key: ValueKey(
          '${_farmId ?? 0}-${_cropSplitId ?? 0}-${_cropOptions.length}',
        ),
        initialValue: _cropOptions.any((crop) => crop.id == _cropSplitId)
            ? _cropSplitId
            : 0,
        style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
        decoration: _fieldDecoration(
          hintText: _isLoadingCrops
              ? 'Loading crops...'
              : _farmId == null
              ? 'Select a farm first'
              : null,
        ),
        items: [
          const DropdownMenuItem(value: 0, child: Text('All crops')),
          ..._cropOptions.map(
            (crop) =>
                DropdownMenuItem(value: crop.id, child: Text(crop.cropName)),
          ),
        ],
        onChanged: _farmId == null || _isLoadingCrops || _taskType == 'other'
            ? null
            : (value) => setState(
                () => _cropSplitId = value == null || value == 0 ? null : value,
              ),
      ),
      if (_cropLoadError != null) ...[
        const SizedBox(height: 5),
        Text(
          _cropLoadError!,
          style: const TextStyle(color: AppColors.danger, fontSize: 12),
        ),
      ],
    ],
  );

  Widget _buildTaskTypeFilter() => _buildLabeledField(
    label: 'Task type',
    child: DropdownButtonFormField<String>(
      initialValue: _taskType,
      style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
      decoration: _fieldDecoration(),
      items: const [
        DropdownMenuItem(value: 'all', child: Text('All tasks')),
        DropdownMenuItem(value: 'farm_crop', child: Text('Farm / crop tasks')),
        DropdownMenuItem(
          value: 'other',
          child: Text('Other tasks (no farm or crop)'),
        ),
      ],
      onChanged: (value) {
        if (value == null) return;
        setState(() {
          _taskType = value;
          if (value == 'other') {
            _farmId = null;
            _cropSplitId = null;
            _cropOptions = [];
            _cropLoadError = null;
          }
        });
      },
    ),
  );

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
    String? helperText,
    Widget? suffixIcon,
  }) => InputDecoration(
    hintText: hintText,
    hintStyle: const TextStyle(color: Color(0xFFA0AAB4), fontSize: 12),
    helperText: helperText,
    helperStyle: const TextStyle(fontSize: 11, color: Color(0xFF7B8D99)),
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

  Future<void> _onFarmChanged(int? value) async {
    final farmId = value == null || value == 0 ? null : value;
    setState(() {
      _farmId = farmId;
      _cropSplitId = null;
      _cropOptions = [];
      _cropLoadError = null;
    });
    if (farmId != null) await _loadCropOptions(farmId);
  }

  Future<void> _loadCropOptions(int farmId) async {
    setState(() {
      _isLoadingCrops = true;
      _cropLoadError = null;
    });
    try {
      final options = await widget.loadCropOptions(farmId);
      if (!mounted || _farmId != farmId) return;
      setState(() {
        _cropOptions = options;
        if (_cropSplitId != null &&
            !options.any((crop) => crop.id == _cropSplitId)) {
          _cropSplitId = null;
        }
      });
    } catch (_) {
      if (mounted && _farmId == farmId) {
        setState(() => _cropLoadError = 'Could not load crops for this farm.');
      }
    } finally {
      if (mounted && _farmId == farmId) {
        setState(() => _isLoadingCrops = false);
      }
    }
  }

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
      TaskFilterValues(
        fromDate: _fromDate,
        toDate: _toDate,
        employeeId: _employeeId,
        farmId: _farmId,
        cropSplitId: _cropSplitId,
        taskType: _taskType,
      ),
    );
  }
}
