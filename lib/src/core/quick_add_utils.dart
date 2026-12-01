String normalizeQuickAddName(String value) =>
    value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

String normalizeQuickAddPhone(String value) =>
    value.replaceAll(RegExp(r'\D'), '');

String? findQuickAddName(Iterable<String> names, String value) {
  final normalized = normalizeQuickAddName(value);
  if (normalized.isEmpty) return null;

  for (final name in names) {
    if (normalizeQuickAddName(name) == normalized) return name;
  }
  return null;
}

List<String> uniqueQuickAddNames(Iterable<String> names) {
  final unique = <String>[];
  for (final name in names) {
    if (name.trim().isNotEmpty && findQuickAddName(unique, name) == null) {
      unique.add(name);
    }
  }
  return unique;
}
