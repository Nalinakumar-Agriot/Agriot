import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_colors.dart';
import 'quick_add_utils.dart';

/// Shows a bottom sheet with existing API items to pick from, plus an
/// option to type a new one.
///
/// [title]       — e.g. "Location", "Category", "Vendor"
/// [hint]        — placeholder / example text for the new-name field
/// [existingItems] — list of names already fetched from the API
/// [onSubmit]    — called when user taps Add for a new name.
///   Return the display name on success → sheet closes + success toast.
///   Return null to keep the sheet open (e.g. duplicate).
/// [onSelect]    — called when user taps an existing item.
///   Return the display name on success → sheet closes + success toast.
///   Return null to keep the sheet open.
/// [showCategoryLayout] — shows the web-parity Warehouse/Machinery/Tools
///   layout selector for category creation.
/// [onSubmitWithLayout] — called for a new item when the layout selector is
///   enabled.
void showQuickAddBottomSheet({
  required String title,
  required String hint,
  required List<String> existingItems,
  required Future<String?> Function(String name) onSubmit,
  required Future<String?> Function(String name) onSelect,
  bool showCategoryLayout = false,
  String initialLayout = 'Warehouse',
  Future<String?> Function(String name, String layout)? onSubmitWithLayout,
}) {
  final nameCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final availableItems = uniqueQuickAddNames(existingItems);
  String filter = '';
  String selectedLayout = initialLayout;
  bool isSubmitting = false;
  String? duplicateMatch;

  Future<void> selectOrAdd(
    String name,
    StateSetter setSheetState,
    BuildContext sheetContext,
  ) async {
    if (isSubmitting) return;
    final trimmed = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) return;

    final existing = findQuickAddName(availableItems, trimmed);
    if (existing != null) {
      setSheetState(() => isSubmitting = true);
      String? result;
      try {
        result = await onSelect(existing);
      } catch (error) {
        Get.snackbar(
          'Error',
          'Failed to select $title: $error',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } finally {
        if (sheetContext.mounted) {
          setSheetState(() => isSubmitting = false);
        }
      }
      if (result != null) {
        Get.back();
        Get.snackbar(
          'Success',
          '$title "$result" selected',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } else {
      if (!formKey.currentState!.validate()) return;
      setSheetState(() => isSubmitting = true);
      String? result;
      try {
        result = showCategoryLayout && onSubmitWithLayout != null
            ? await onSubmitWithLayout(trimmed, selectedLayout)
            : await onSubmit(trimmed);
      } catch (error) {
        Get.snackbar(
          'Error',
          'Failed to add $title: $error',
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } finally {
        if (sheetContext.mounted) {
          setSheetState(() => isSubmitting = false);
        }
      }
      if (result != null) {
        Get.back();
        Get.snackbar(
          'Success',
          '$title "$result" added',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  Get.bottomSheet(
    Container(
      constraints: BoxConstraints(maxHeight: Get.height * 0.85, minHeight: 0),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          final filtered = filter.isEmpty
              ? availableItems
              : availableItems
                    .where(
                      (e) => e.toLowerCase().contains(filter.toLowerCase()),
                    )
                    .toList();

          return Column(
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
              const SizedBox(height: 16),
              Text(
                'Select $title',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Choose existing or add a new one',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 16),

              // Search / filter field
              TextField(
                autofocus: true,
                onChanged: (v) => setSheetState(() => filter = v),
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search $title...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (showCategoryLayout) ...[
                const Text(
                  'Use Fields Layout From:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
                RadioGroup<String>(
                  groupValue: selectedLayout,
                  onChanged: (value) {
                    if (!isSubmitting && value != null) {
                      setSheetState(() => selectedLayout = value);
                    }
                  },
                  child: Column(
                    children:
                        [
                              ('Warehouse', 'Warehouse Stock'),
                              ('Machinery', 'Machinery'),
                              ('Tools', 'Tools'),
                            ]
                            .map(
                              (option) => Material(
                                color: Colors.transparent,
                                child: RadioListTile<String>(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    option.$2,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  value: option.$1,
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ),
                const SizedBox(height: 4),
              ],

              // Existing items list
              Flexible(
                fit: FlexFit.loose,
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No existing $title found.\nType a new name below.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) => Material(
                          color: Colors.transparent,
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.primary.withAlpha(25),
                              child: Text(
                                filtered[i].isNotEmpty
                                    ? filtered[i][0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            title: Text(
                              filtered[i],
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              size: 20,
                              color: Color(0xFF94A3B8),
                            ),
                            onTap: isSubmitting
                                ? null
                                : () => selectOrAdd(
                                    filtered[i],
                                    setSheetState,
                                    context,
                                  ),
                          ),
                        ),
                      ),
              ),

              // Add new section
              const Divider(height: 1),
              const SizedBox(height: 12),
              Text(
                'Or add a new $title',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 8),
              Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: nameCtrl,
                            enabled: !isSubmitting,
                            onChanged: (value) => setSheetState(
                              () => duplicateMatch = findQuickAddName(
                                availableItems,
                                value,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return '$title name is required';
                              }
                              return null;
                            },
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              hintText: 'e.g. $hint',
                              filled: true,
                              fillColor: const Color(0xFFF8FAFC),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE2E8F0),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.redAccent,
                                ),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Colors.redAccent,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: isSubmitting
                              ? null
                              : () => selectOrAdd(
                                  nameCtrl.text,
                                  setSheetState,
                                  context,
                                ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: isSubmitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  duplicateMatch == null
                                      ? 'Add'
                                      : 'Select Existing',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                        ),
                      ],
                    ),
                    if (duplicateMatch != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Already available: "$duplicateMatch" — it will be selected',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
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
        },
      ),
    ),
    isScrollControlled: true,
    ignoreSafeArea: false,
  );
}
