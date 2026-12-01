import 'dart:math';

import 'package:argiot/src/app/widgets/custom_app_bar.dart';
import 'package:argiot/src/app/widgets/safe_google_map.dart';
import 'package:argiot/src/app/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../../core/app_colors.dart';
import '../../../../../core/app_style.dart';
import '../../../../service/utils/utils.dart';
import '../../../../widgets/inputfiled_lable_text.dart';
import '../../../registration/model/dropdown_item.dart';
import '../../controller/land_controller.dart';

class LandAddPage extends GetView<LandController> {
  const LandAddPage({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.showLandLimitWarningOnPageOpen();
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        titleText: controller.landId.value != 0
            ? 'Edit Farm Land'
            : 'Add New Farm',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildIdentitySection(),
                    const SizedBox(height: 10),

                    _buildAssignManagersSection(),
                    const SizedBox(height: 10),

                    _buildAdvancedDetailsToggle(),
                    Obx(() {
                      if (!controller.showAdvancedDetails.value) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          _buildSoilAndIrrigationSection(),
                          const SizedBox(height: 8),
                          _buildWaterSourcesSection(),
                          const SizedBox(height: 8),
                          _buildElectricitySection(),
                          const SizedBox(height: 8),
                          _buildFarmingAndFencingSection(),
                          const SizedBox(height: 8),
                          _buildFarmDocumentationSection(),
                          const SizedBox(height: 8),
                          _buildNotesSection(),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildActionButtons(),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // ADVANCED DETAILS TOGGLE
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildAdvancedDetailsToggle() => Obx(
    () => Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: AppStyle.decoration.copyWith(
        border: Border.all(
          color: controller.showAdvancedDetails.value
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.border,
        ),
        boxShadow: controller.showAdvancedDetails.value
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: controller.showAdvancedDetails.value
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.tune_rounded,
              size: 18,
              color: controller.showAdvancedDetails.value
                  ? AppColors.primary
                  : AppColors.disable,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Advanced Details',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: controller.showAdvancedDetails.value
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  controller.showAdvancedDetails.value
                      ? 'Soil, irrigation, electricity & more'
                      : 'Tap to configure soil, irrigation, electricity & more',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: controller.showAdvancedDetails.value,
            onChanged: (value) => controller.showAdvancedDetails.value = value,
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.primary.withValues(alpha: 0.3),
            inactiveThumbColor: AppColors.white,
            inactiveTrackColor: AppColors.trackInactive,
          ),
        ],
      ),
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 1: FARM IDENTITY & LOCATION
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildIdentitySection() => _buildSectionCard(
    icon: Icons.landscape_rounded,
    iconColor: AppColors.primary,
    title: 'Farm Identity & Geography',
    subtitle: 'Farm name, acreage, coordinates, and postal address',
    children: [
      _buildTextField(
        label: 'Farm Name',
        isRequired: true,
        controller: controller.landIdController,
        hint: 'e.g. Green Valley Farm - Sector A',
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Farm name is required' : null,
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Obx(() {
              final maxAllowed = controller.maxAllowedFarmAcres;
              final maxValue = controller.hasUnlimitedAcreLimit
                  ? null
                  : maxAllowed?.toStringAsFixed(2);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const InputfiledLableText(
                        "Total Farm Area",
                        isRequired: true,
                      ),
                      if (maxValue != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Maximum: $maxValue acres',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  TextFormField(
                    controller: controller.measurementController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: controller.totalAreaValidator,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g., 15.5 acres',
                      hintStyle: const TextStyle(
                        color: AppColors.disable,
                        fontSize: 13,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      fillColor: AppColors.background,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.danger),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.danger),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Major Crops',
                  onQuickAdd: () => controller.showQuickAddCrop(),
                ),
                const SizedBox(height: 5),
                Obx(
                  () => _buildMultiCropDropdown(
                    items: controller.cropTypes,
                    selectedItems: controller.selectedCropTypes,
                    hint: 'Select',
                    onChanged: (items) =>
                        controller.selectedCropTypes.assignAll(items),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              label: 'Latitude',
              controller: controller.latController,
              hint: 'e.g. 11.23456',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              label: 'Longitude',
              controller: controller.lngController,
              hint: 'e.g. 78.90123',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      const InputfiledLableText('Farm Boundary (Map Coordinates)'),
      const SizedBox(height: 5),
      Obx(() => _buildMapCoordinatesField()),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('State'),
                const SizedBox(height: 5),
                Obx(
                  () => _buildDropdownItemDropdown(
                    items: controller.stateList,
                    selectedItem: controller.selectedState.value,
                    hint: 'Select',
                    onChanged: (v) {
                      controller.selectedState.value = v;
                      if (v != null) controller.loadDistricts(v.id);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('District'),
                const SizedBox(height: 5),
                Obx(
                  () => _buildDropdownItemDropdown(
                    items: controller.districtList,
                    selectedItem: controller.selectedDistrict.value,
                    hint: 'Select',
                    onChanged: (v) {
                      controller.selectedDistrict.value = v;
                      if (v != null) controller.loadTaluks(v.id);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('Taluk'),
                const SizedBox(height: 5),
                Obx(
                  () => _buildDropdownItemDropdown(
                    items: controller.talukList,
                    selectedItem: controller.selectedTaluk.value,
                    hint: 'Select',
                    onChanged: (v) => controller.selectedTaluk.value = v,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              label: 'Srvey Number',
              controller: controller.doorController,
              hint: 'e.g. 42/B',
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              label: 'Street',
              controller: controller.streetController,
              hint: 'e.g. North Canal Road',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              label: 'Pincode',
              isRequired: true,
              controller: controller.pincodeController,
              hint: 'e.g. 641001',
              validator: validatePincode,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _buildTextField(
        label: 'Full Address',
        controller: controller.addressController,
        hint: 'Complete postal or village address details...',
        minLines: 2,
        maxLines: 3,
      ),
    ],
  );

  // ASSIGN MANAGER(S)
  Widget _buildAssignManagersSection() => _buildSectionCard(
    icon: Icons.manage_accounts_rounded,
    iconColor: AppColors.primary,
    title: 'Assign Manager(s)',
    subtitle: 'Optional multi-assign',
    children: [
      Row(
        children: [
          const InputfiledLableText('Manager(s)'),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'Multi-Assign (Optional)',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 5),
      Obx(() {
        final selected = controller.selectedManagers;
        final label = selected.isEmpty
            ? 'Select managers'
            : selected.map((manager) => manager.name).join(', ');
        final loading = controller.isLoadingManager.value;
        final hasManagers = controller.managers.isNotEmpty;
        return InkWell(
          onTap: !loading && hasManagers ? _showManagerSelector : null,
          borderRadius: BorderRadius.circular(8),
          child: InputDecorator(
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 13,
              ),
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            child: Text(
              loading
                  ? 'Loading...'
                  : hasManagers
                  ? label
                  : 'No managers available',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: selected.isEmpty
                    ? AppColors.disable
                    : AppColors.textPrimary,
              ),
            ),
          ),
        );
      }),
    ],
  );

  Future<void> _showManagerSelector() async {
    final selectedIds = controller.selectedManagers
        .map((manager) => manager.id)
        .toSet();
    await showModalBottomSheet<void>(
      context: Get.context!,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Assign Manager(s)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: controller.managers
                        .map(
                          (manager) => CheckboxListTile(
                            dense: true,
                            value: selectedIds.contains(manager.id),
                            title: Text(
                              manager.name,
                              style: const TextStyle(fontSize: 13),
                            ),
                            onChanged: (checked) {
                              setSheetState(() {
                                if (checked == true) {
                                  selectedIds.add(manager.id);
                                } else {
                                  selectedIds.remove(manager.id);
                                }
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      controller.selectedManagers.assignAll(
                        controller.managers.where(
                          (manager) => selectedIds.contains(manager.id),
                        ),
                      );
                      Get.back();
                    },
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // MAP COORDINATES / GEO-MARKS PICKER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildMapCoordinatesField() {
    final hasMarks = controller.geoMarks.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: controller.listpickLocation,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: hasMarks
                  ? AppColors.primary.withValues(alpha: 0.05)
                  : AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasMarks
                    ? AppColors.primary.withValues(alpha: 0.4)
                    : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: hasMarks
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    hasMarks ? Icons.check_circle_outline : Icons.map_outlined,
                    size: 18,
                    color: hasMarks ? AppColors.primary : AppColors.disable,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasMarks
                            ? 'Boundary marked (${controller.geoMarks.length} points)'
                            : 'Mark farm boundary on map',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: hasMarks
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasMarks
                            ? '${_formatCoord(controller.geoMarks.first)} — tap to edit'
                            : 'Tap to open map & drop geo-marks (min. 3 points)',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: hasMarks ? AppColors.primary : AppColors.disable,
                ),
              ],
            ),
          ),
        ),
        if (hasMarks) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 160,
              width: double.infinity,
              child: _buildBoundaryPreview(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBoundaryPreview() {
    final points = controller.geoMarks
        .map((p) => LatLng((p[0] as num).toDouble(), (p[1] as num).toDouble()))
        .toList();
    return SafeGoogleMap(
      mapBuilder: (context, mapKey) => GoogleMap(
        key: mapKey,
        initialCameraPosition: CameraPosition(target: points.first, zoom: 16),
        mapType: MapType.satellite,
        polygons: {
          Polygon(
            polygonId: const PolygonId('farm_boundary'),
            points: points,
            fillColor: AppColors.primary.withValues(alpha: 0.15),
            strokeColor: AppColors.primary,
            strokeWidth: 3,
            geodesic: true,
          ),
        },
        markers: {
          Marker(
            markerId: const MarkerId('farm_start'),
            position: points.first,
          ),
        },
        onMapCreated: (mapController) {
          if (points.length > 2) {
            final lats = points.map((p) => p.latitude).toList();
            final lngs = points.map((p) => p.longitude).toList();
            final southwest = LatLng(lats.reduce(min), lngs.reduce(min));
            final northeast = LatLng(lats.reduce(max), lngs.reduce(max));
            mapController.animateCamera(
              CameraUpdate.newLatLngBounds(
                LatLngBounds(southwest: southwest, northeast: northeast),
                40,
              ),
            );
          }
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        onTap: (_) => controller.listpickLocation(),
      ),
    );
  }

  String _formatCoord(dynamic point) {
    try {
      final lat = (point[0] as num).toDouble();
      final lng = (point[1] as num).toDouble();
      return '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
    } catch (_) {
      return point.toString();
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 2: SOIL HEALTH & IRRIGATION
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSoilAndIrrigationSection() => _buildSectionCard(
    icon: Icons.science_outlined,
    iconColor: AppColors.info,
    title: 'Soil Health & Irrigation',
    subtitle: 'Soil classification, acidity index and watering methods',
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InputfiledLableText('Health Indicator'),
                const SizedBox(height: 5),
                Obx(
                  () => _buildStringDropdown(
                    items: controller.healthIndicators,
                    selectedItem: controller.selectedHealthIndicator.value,
                    hint: 'Select',
                    onChanged: (v) =>
                        controller.selectedHealthIndicator.value = v,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Soil Type',
                  onQuickAdd: () => controller.showQuickAddSoilType(),
                ),
                const SizedBox(height: 5),
                Obx(
                  () => _buildStringDropdown(
                    items: controller.soilTypes,
                    selectedItem: controller.selectedSoilTypeStr.value,
                    hint: 'Select',
                    onChanged: (v) => controller.selectedSoilTypeStr.value = v,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              label: 'Soil pH',
              controller: controller.soilPhController,
              hint: 'e.g. 6.5',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Irrigation Type',
                  onQuickAdd: () => controller.showQuickAddIrrigationType(),
                ),
                const SizedBox(height: 5),
                Obx(
                  () => _buildStringDropdown(
                    items: controller.irrigationTypes,
                    selectedItem: controller.selectedIrrigationType.value,
                    hint: 'Select Irrigation',
                    onChanged: (v) =>
                        controller.selectedIrrigationType.value = v,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 3: WATER SOURCES
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildWaterSourcesSection() => _buildSectionCard(
    icon: Icons.water_drop_rounded,
    iconColor: AppColors.cyan,
    title: 'Water Sources',
    subtitle: 'Add borewells, open wells, canals or river connections',
    children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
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
                        'Water Source Type',
                        onQuickAdd: () => controller.showQuickAddWaterSource(),
                      ),
                      const SizedBox(height: 5),
                      Obx(
                        () => _buildStringDropdown(
                          items: controller.waterSourceTypes,
                          selectedItem:
                              controller.selectedWaterSourceType.value,
                          hint: 'Select',
                          onChanged: (v) =>
                              controller.selectedWaterSourceType.value = v,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    label: 'Motor Details',
                    controller: controller.waterSourceMotorController,
                    hint: 'e.g. 7.5 HP Submersible',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildTextField(
              label: 'Water Source Location / Remarks',
              controller: controller.waterSourceDetailsController,
              hint: 'e.g. Borewell #2 near south pump house',
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => controller.addWaterSourceRecord(),
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Add Water Source',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.cyan,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      Obx(() {
        if (controller.waterSourceRecords.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _buildEmptySectionPlaceholder(
              icon: Icons.water_drop_outlined,
              text: 'No water sources recorded yet.',
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            children: List.generate(controller.waterSourceRecords.length, (i) {
              final r = controller.waterSourceRecords[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.cyan.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.water_drop,
                        size: 16,
                        color: AppColors.cyan,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r['type'] ?? 'Water Source',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Motor: ${r['motor']?.isNotEmpty == true ? r['motor'] : 'N/A'} • ${r['details']?.isNotEmpty == true ? r['details'] : 'No extra notes'}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                        size: 20,
                      ),
                      onPressed: () => controller.removeWaterSourceRecord(i),
                      tooltip: 'Remove',
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      }),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 4: ELECTRICITY & POWER
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildElectricitySection() => _buildSectionCard(
    icon: Icons.electric_bolt_rounded,
    iconColor: AppColors.warning,
    title: 'Electricity & Utilities',
    subtitle:
        'Grid supply connections, free agriculture power & consumer numbers',
    children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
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
                        'Electricity Type',
                        onQuickAdd: () =>
                            controller.showQuickAddElectricityType(),
                      ),
                      const SizedBox(height: 5),
                      Obx(
                        () => _buildStringDropdown(
                          items: controller.electricityTypes,
                          selectedItem:
                              controller.selectedElectricityType.value,
                          hint: 'Select',
                          onChanged: (v) =>
                              controller.selectedElectricityType.value = v,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    label: 'Consumer Number',
                    controller: controller.electricityCustomerNoController,
                    hint: 'e.g. EB-987456',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildTextField(
              label: 'Tariff / Payment Info',
              controller: controller.electricityPaymentDetailsController,
              hint: 'e.g. Free Agriculture Scheme',
            ),
            const SizedBox(height: 8),
            _buildTextField(
              label: 'Substation / Transformer',
              controller: controller.electricityDetailsController,
              hint: 'e.g. Feeder #3 South',
            ),

            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => controller.addElectricityRecord(),
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Add Power Connection',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      Obx(() {
        if (controller.electricityRecords.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _buildEmptySectionPlaceholder(
              icon: Icons.electric_bolt_outlined,
              text: 'No electricity connections recorded yet.',
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            children: List.generate(controller.electricityRecords.length, (i) {
              final r = controller.electricityRecords[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.electric_bolt,
                        size: 16,
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r['type'] ?? 'Power Connection',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Consumer: ${r['customer_no']?.isNotEmpty == true ? r['customer_no'] : 'N/A'} • ${r['details']?.isNotEmpty == true ? r['details'] : 'No remarks'}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                        size: 20,
                      ),
                      onPressed: () => controller.removeElectricityRecord(i),
                      tooltip: 'Remove',
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      }),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 5: FARMING TYPE & FENCING
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildFarmingAndFencingSection() => _buildSectionCard(
    icon: Icons.fence_rounded,
    iconColor: AppColors.indigo,
    title: 'Farming Practice & Perimeter Security',
    subtitle: 'Organic certification, fencing structure & maintenance cycles',
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Farming Type',
                  onQuickAdd: () => controller.showQuickAddFarmingType(),
                ),
                const SizedBox(height: 5),
                Obx(
                  () => _buildStringDropdown(
                    items: controller.farmingTypes,
                    selectedItem: controller.selectedFarmingType.value,
                    hint: 'Select',
                    onChanged: (v) => controller.selectedFarmingType.value = v,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              label: 'Organic Reg Number',
              controller: controller.organicRegNoController,
              hint: 'e.g. ORG-IND-2026-88',
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Fencing Type',
                  onQuickAdd: () => controller.showQuickAddFencingType(),
                ),
                const SizedBox(height: 5),
                Obx(
                  () => _buildStringDropdown(
                    items: controller.fencingTypes,
                    selectedItem: controller.selectedFencingType.value,
                    hint: 'Select Fencing',
                    onChanged: (v) => controller.selectedFencingType.value = v,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabelWithQuickAdd(
                  'Maintenance Schedule',
                  onQuickAdd: () =>
                      controller.showQuickAddMaintenanceSchedule(),
                ),
                const SizedBox(height: 5),
                Obx(
                  () => _buildStringDropdown(
                    items: controller.maintenanceSchedules,
                    selectedItem: controller.selectedMaintenanceSchedule.value,
                    hint: 'Select',
                    onChanged: (v) =>
                        controller.selectedMaintenanceSchedule.value = v,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      _buildTextField(
        label: 'Fencing Details & Boundary Markers',
        controller: controller.fencingDetailsController,
        hint:
            'e.g. Solar fencing with stone pillars on North & East perimeter...',
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 6: FARM DOCUMENTATION
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildFarmDocumentationSection() => _buildSectionCard(
    icon: Icons.folder_shared_rounded,
    iconColor: AppColors.purple,
    title: 'Farm Legal Documents',
    subtitle: 'Upload Patta, Chitta, FMB maps, soil test records & deeds',
    children: [
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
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
                        'Document Type',
                        onQuickAdd: () => controller.showQuickAddDocumentType(),
                      ),
                      const SizedBox(height: 5),
                      Obx(
                        () => _buildStringDropdown(
                          items: controller.docTypeList,
                          selectedItem: controller.selectedFarmDocType.value,
                          hint: 'Select',
                          onChanged: (v) =>
                              controller.selectedFarmDocType.value = v,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    label: 'Document Label',
                    controller: controller.documentNameController,
                    hint: 'e.g. Survey Deed 2026',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => controller.addFarmDocumentRecord(),
                icon: const Icon(Icons.upload_file_rounded, size: 16),
                label: const Text(
                  'Upload & Attach Document',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purple,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      Obx(() {
        if (controller.farmDocumentRecords.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _buildEmptySectionPlaceholder(
              icon: Icons.description_outlined,
              text: 'No farm legal documents attached yet.',
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            children: List.generate(controller.farmDocumentRecords.length, (i) {
              final r = controller.farmDocumentRecords[i];
              final hasFile =
                  r['file_url'] != null && (r['file_url'] as String).isNotEmpty;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: AppColors.purple.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.file_present_rounded,
                        size: 16,
                        color: AppColors.purple,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r['type'] ?? 'Document',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            r['name'] ?? 'Attached Document',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (hasFile)
                      IconButton(
                        icon: const Icon(
                          Icons.visibility_outlined,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        onPressed: () => openDocument(r['file_url']!),
                        tooltip: 'View Document',
                      ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                        size: 20,
                      ),
                      onPressed: () => controller.removeFarmDocumentRecord(i),
                      tooltip: 'Remove',
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      }),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION 7: NOTES & REMARKS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildNotesSection() => _buildSectionCard(
    icon: Icons.edit_note_rounded,
    iconColor: AppColors.slate,
    title: 'Farm Notes & Additional Context',
    subtitle:
        'Crop rotation history, seasonal flood markers & supervisor instructions',
    children: [
      _buildTextField(
        label: 'Field Notes',
        controller: controller.notesController,
        hint:
            'Enter any additional observations, access road guidance, or historical yields...',
        minLines: 3,
        maxLines: 5,
      ),
    ],
  );

  // ═══════════════════════════════════════════════════════════════════
  // SUBMIT & ACTION BUTTONS
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildActionButtons() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  foregroundColor: AppColors.textSecondary,
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Obx(() {
              final isBusy = controller.isSubmitting.value;
              final isEdit = controller.landId.value != 0;
              // final isLandLimitReached =
              //     !isEdit && controller.module.landLimit.value == 0;
              return SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: isBusy ? null : () => controller.submitForm(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: isBusy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline, size: 18),
                  label: Text(
                    isBusy
                        ? (isEdit ? 'Updating Farm...' : 'Saving Farm...')
                        : (isEdit ? 'Update Farm Land' : 'Save Farm Land'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    ),
  );

  // ═══════════════════════════════════════════════════════════════════
  // SECTION CARD SHELL
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) => Container(
    padding: const EdgeInsets.all(10),
    decoration: AppStyle.decoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              height: 16,
              width: 4,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(8),
              ),
              // child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  // const SizedBox(height: 1),
                  // Text(
                  //   subtitle,
                  //   style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                  // ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );

  Widget _buildLabelWithQuickAdd(String text, {VoidCallback? onQuickAdd}) =>
      Row(
        children: [
          Expanded(child: InputfiledLableText(text)),
          if (onQuickAdd != null)
            GestureDetector(
              onTap: onQuickAdd,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    size: 12,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 3),
                  Text(
                    'Quick Add',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
    TextInputType keyboardType = TextInputType.text,
    int? minLines,
    int? maxLines,
    bool isRequired = false,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InputfiledLableText(label, isRequired: isRequired),
      const SizedBox(height: 5),
      TextFormField(
        controller: controller,
        inputFormatters: inputFormatters,
        keyboardType: keyboardType,
        validator: validator,
        minLines: minLines,
        maxLines: maxLines ?? 1,
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.disable, fontSize: 13),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          fillColor: AppColors.background,
          filled: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.danger),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.danger),
          ),
        ),
      ),
    ],
  );

  Widget _buildStringDropdown({
    required List<String> items,
    required String? selectedItem,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) => SearchableDropdown<String>(
    value: selectedItem,
    displayItem: (item) => item,
    hint: Text(
      hint,
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
      style: const TextStyle(fontSize: 13, color: AppColors.disable),
    ),
    items: items
        .map(
          (item) => DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
    decoration: InputDecoration(
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
  );

  Widget _buildDropdownItemDropdown({
    required List<AppDropdownItem> items,
    required AppDropdownItem? selectedItem,
    required String hint,
    required ValueChanged<AppDropdownItem?> onChanged,
  }) => SearchableDropdown<AppDropdownItem>(
    value: selectedItem,
    displayItem: (item) => item.name,
    hint: Text(
      hint,
      style: const TextStyle(fontSize: 10, color: AppColors.disable),
    ),
    items: items
        .map(
          (item) => DropdownMenuItem<AppDropdownItem>(
            value: item,
            child: Text(
              item.name,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList(),
    onChanged: onChanged,
    decoration: InputDecoration(
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
  );

  Widget _buildMultiCropDropdown({
    required List<AppDropdownItem> items,
    required List<AppDropdownItem> selectedItems,
    required String hint,
    required ValueChanged<List<AppDropdownItem>> onChanged,
  }) {
    final selectedNames = selectedItems.map((item) => item.name).join(', ');
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () async {
        final selectedIds = selectedItems.map((item) => item.id).toSet();
        await showModalBottomSheet<void>(
          context: Get.context!,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) => StatefulBuilder(
            builder: (context, setState) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Select',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: items
                            .map(
                              (item) => CheckboxListTile(
                                value: selectedIds.contains(item.id),
                                title: Text(item.name),
                                activeColor: AppColors.primary,
                                contentPadding: EdgeInsets.zero,
                                onChanged: (checked) => setState(() {
                                  if (checked == true) {
                                    selectedIds.add(item.id);
                                  } else {
                                    selectedIds.remove(item.id);
                                  }
                                }),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          onChanged(
                            items
                                .where((item) => selectedIds.contains(item.id))
                                .toList(),
                          );
                          Navigator.of(context).pop();
                        },
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      child: InputDecorator(
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
        ),
        child: Text(
          selectedNames.isEmpty ? hint : selectedNames,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            color: selectedNames.isEmpty
                ? AppColors.disable
                : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySectionPlaceholder({
    required IconData icon,
    required String text,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.border, style: BorderStyle.solid),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: AppColors.disable),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}
