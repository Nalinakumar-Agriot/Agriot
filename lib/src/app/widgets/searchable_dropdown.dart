import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

class SearchableDropdown<T> extends StatefulWidget {
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final String Function(T) displayItem;
  final Widget? hint;
  final FormFieldValidator<T>? validator;
  final InputDecoration? decoration;

  const SearchableDropdown({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    required this.displayItem,
    this.hint,
    this.validator,
    this.decoration,
  });

  @override
  State<SearchableDropdown<T>> createState() => _SearchableDropdownState<T>();
}

class _SearchableDropdownState<T> extends State<SearchableDropdown<T>> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DropdownButtonFormField2<T>(
    isExpanded: true,
    isDense: true,
    value: widget.value,
    items: widget.items,
    onChanged: widget.onChanged,
    hint: widget.hint,
    validator: widget.validator,
    decoration:
        widget.decoration ??
        InputDecoration(
          hintStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Color.fromARGB(255, 106, 109, 119),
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
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 12,
          ),
          isDense: true,
        ),
    iconStyleData: const IconStyleData(
      icon: Icon(Icons.expand_more, color: Color(0xFF5A6B7C)),
    ),
    dropdownStyleData: const DropdownStyleData(maxHeight: 300),
    style: const TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      color: Color(0xFF262D4A),
    ),
    dropdownSearchData: DropdownSearchData<T>(
      searchController: searchController,
      searchInnerWidget: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: TextField(
          controller: searchController,
          decoration: InputDecoration(
            hintText: 'Search...',
            prefixIcon: const Icon(Icons.search, size: 20),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 10,
            ),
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
          ),
        ),
      ),
      searchInnerWidgetHeight: 50,
      searchMatchFn: (DropdownMenuItem<T> item, String searchValue) {
        if (item.value == null) return false;
        return widget
            .displayItem(item.value as T)
            .toLowerCase()
            .contains(searchValue.toLowerCase());
      },
    ),
  );
}
