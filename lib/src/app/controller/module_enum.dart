/// Enum representing all application modules used for module management
/// and manager permission checks.
enum AppModule {
  dashboards('Dashboards'),
  farms('Farms'),
  marketResourcesHub('Market & Resources Hub'),
  task('Task'),
  sales('Sales'),
  inventory('Inventory'),
  expenses('Expenses'),
  employee('Employee'),
  reports('Reports');

  const AppModule(this.label);

  /// Display name of the module (matches the permission strings used by the API).
  final String label;

  /// All module values as a list.
  static const List<AppModule> all = AppModule.values;

  /// Lookup an [AppModule] by its display label (case-insensitive).
  static AppModule? fromLabel(String label) {
    for (final m in AppModule.values) {
      if (m.label.toLowerCase() == label.toLowerCase()) return m;
    }
    return null;
  }
}
