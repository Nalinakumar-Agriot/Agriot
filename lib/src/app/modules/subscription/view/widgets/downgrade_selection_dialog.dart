import 'package:flutter/material.dart';

import '../../../../../core/app_colors.dart';

Future<Map<String, List<int>>?> showDowngradeSelectionDialog(
  BuildContext context,
  Map<String, dynamic> requirements,
) {
  final rawFarms = requirements['farms'];
  final farms = rawFarms is List
      ? rawFarms
            .whereType<Map>()
            .map((farm) => Map<String, dynamic>.from(farm))
            .toList()
      : <Map<String, dynamic>>[];
  final farmIds = farms
      .map((farm) => int.tryParse(farm['id']?.toString() ?? ''))
      .whereType<int>()
      .toSet();
  final cropIds = <int>{};
  for (final farm in farms) {
    final rawCrops = farm['crops'];
    if (rawCrops is List) {
      for (final crop in rawCrops.whereType<Map>()) {
        final cropId = int.tryParse(crop['id']?.toString() ?? '');
        if (cropId != null) cropIds.add(cropId);
      }
    }
  }

  final maxLands = int.tryParse(requirements['max_lands']?.toString() ?? '');
  final maxCrops = int.tryParse(requirements['max_crops']?.toString() ?? '');
  final maxAcres = double.tryParse(requirements['max_acres']?.toString() ?? '');
  final selectedFarms = <int>{...farmIds};
  final selectedCrops = <int>{...cropIds};

  return showDialog<Map<String, List<int>>>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) {
        final selectedAcres = farms
            .where(
              (farm) => selectedFarms.contains(
                int.tryParse(farm['id']?.toString() ?? ''),
              ),
            )
            .fold<double>(
              0,
              (total, farm) =>
                  total +
                  (double.tryParse(farm['area']?.toString() ?? '') ?? 0),
            );
        final selectedFarmCropIds = <int>{};
        for (final farm in farms) {
          final farmId = int.tryParse(farm['id']?.toString() ?? '');
          final rawCrops = farm['crops'];
          if (farmId == null ||
              !selectedFarms.contains(farmId) ||
              rawCrops is! List) {
            continue;
          }
          for (final crop in rawCrops.whereType<Map>()) {
            final cropId = int.tryParse(crop['id']?.toString() ?? '');
            if (cropId != null) selectedFarmCropIds.add(cropId);
          }
        }

        final hasEnoughFarms =
            farms.isEmpty || selectedFarms.isNotEmpty || maxLands == 0;
        final hasEnoughCrops =
            selectedFarmCropIds.isEmpty ||
            selectedCrops.isNotEmpty ||
            maxCrops == 0;
        final withinFarmLimit =
            maxLands == null || selectedFarms.length <= maxLands;
        final withinCropLimit =
            maxCrops == null || selectedCrops.length <= maxCrops;
        final withinAcreLimit =
            maxAcres == null || selectedAcres <= maxAcres + 0.001;
        final isValid =
            hasEnoughFarms &&
            hasEnoughCrops &&
            withinFarmLimit &&
            withinCropLimit &&
            withinAcreLimit;
        final validationMessage = !hasEnoughFarms
            ? 'Keep at least one farm.'
            : !hasEnoughCrops
            ? 'Keep at least one crop active, or unselect its farm.'
            : !withinFarmLimit
            ? 'Select at most $maxLands farm(s).'
            : !withinCropLimit
            ? 'Select at most $maxCrops crop(s).'
            : !withinAcreLimit
            ? 'Selected farms exceed the $maxAcres acre limit.'
            : null;

        return AlertDialog(
          title: const Text('Choose farms and crops to keep'),
          content: SizedBox(
            width: double.maxFinite,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'The selected package has lower limits. Items not selected will become inactive.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    [
                      if (maxLands != null)
                        'Farms: ${selectedFarms.length}/$maxLands',
                      if (maxCrops != null)
                        'Crops: ${selectedCrops.length}/$maxCrops',
                      if (maxAcres != null)
                        'Area: ${selectedAcres.toStringAsFixed(2)}/$maxAcres acres',
                    ].join(' · '),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (validationMessage != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      validationMessage,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView(
                      shrinkWrap: true,
                      children: farms.map((farm) {
                        final farmId = int.tryParse(
                          farm['id']?.toString() ?? '',
                        );
                        if (farmId == null) return const SizedBox.shrink();
                        final rawCrops = farm['crops'];
                        final crops = rawCrops is List
                            ? rawCrops
                                  .whereType<Map>()
                                  .map(
                                    (crop) => Map<String, dynamic>.from(crop),
                                  )
                                  .toList()
                            : <Map<String, dynamic>>[];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: selectedFarms.contains(farmId),
                              title: Text(farm['name']?.toString() ?? 'Farm'),
                              subtitle: Text(
                                '${farm['area'] ?? 0} acres · ${crops.length} crop(s)',
                              ),
                              onChanged: (checked) {
                                setState(() {
                                  if (checked == true) {
                                    selectedFarms.add(farmId);
                                    for (final crop in crops) {
                                      final id = int.tryParse(
                                        crop['id']?.toString() ?? '',
                                      );
                                      if (id != null) selectedCrops.add(id);
                                    }
                                  } else {
                                    selectedFarms.remove(farmId);
                                    for (final crop in crops) {
                                      final id = int.tryParse(
                                        crop['id']?.toString() ?? '',
                                      );
                                      if (id != null) selectedCrops.remove(id);
                                    }
                                  }
                                });
                              },
                            ),
                            if (selectedFarms.contains(farmId))
                              ...crops.map((crop) {
                                final id = int.tryParse(
                                  crop['id']?.toString() ?? '',
                                );
                                if (id == null) return const SizedBox.shrink();
                                return CheckboxListTile(
                                  contentPadding: const EdgeInsets.only(
                                    left: 28,
                                  ),
                                  dense: true,
                                  value: selectedCrops.contains(id),
                                  title: Text(
                                    crop['name']?.toString() ?? 'Crop',
                                  ),
                                  subtitle: Text(
                                    crop['stage']?.toString() ?? '',
                                  ),
                                  onChanged: (checked) => setState(() {
                                    if (checked == true) {
                                      selectedCrops.add(id);
                                    } else {
                                      selectedCrops.remove(id);
                                    }
                                  }),
                                );
                              }),
                            const Divider(height: 1),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isValid
                  ? () => Navigator.pop(dialogContext, {
                      'farms': selectedFarms.toList(),
                      'crops': selectedCrops.toList(),
                    })
                  : null,
              child: const Text('Continue'),
            ),
          ],
        );
      },
    ),
  );
}
