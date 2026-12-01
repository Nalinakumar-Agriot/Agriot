class ExpenseEditChange {
  final String field;
  final String? before;
  final String? after;

  const ExpenseEditChange({
    required this.field,
    required this.before,
    required this.after,
  });

  factory ExpenseEditChange.fromJson(Map<String, dynamic> json) =>
      ExpenseEditChange(
        field: json['field']?.toString() ?? '',
        before: json['before']?.toString(),
        after: json['after']?.toString(),
      );
}

class ExpenseEditLog {
  final String editorName;
  final DateTime editedAt;
  final List<ExpenseEditChange> changes;

  const ExpenseEditLog({
    required this.editorName,
    required this.editedAt,
    required this.changes,
  });

  factory ExpenseEditLog.fromJson(Map<String, dynamic> json) {
    final rawChanges = json['changes'];
    if (rawChanges is! List) {
      throw const FormatException('Invalid expense edit changes.');
    }

    return ExpenseEditLog(
      editorName: json['editor_name']?.toString() ?? 'Unknown editor',
      editedAt: DateTime.parse(json['edited_at'].toString()),
      changes: rawChanges.map((item) {
        if (item is! Map) {
          throw const FormatException('Invalid expense edit change.');
        }
        return ExpenseEditChange.fromJson(Map<String, dynamic>.from(item));
      }).toList(),
    );
  }
}

class ExpenseEditHistoryResponse {
  final List<ExpenseEditLog> logs;

  const ExpenseEditHistoryResponse({required this.logs});

  factory ExpenseEditHistoryResponse.fromJson(Map<String, dynamic> json) {
    final rawLogs = json['logs'];
    if (rawLogs is! List) {
      throw const FormatException('Invalid expense edit history response.');
    }

    return ExpenseEditHistoryResponse(
      logs: rawLogs.map((item) {
        if (item is! Map) {
          throw const FormatException('Invalid expense edit log.');
        }
        return ExpenseEditLog.fromJson(Map<String, dynamic>.from(item));
      }).toList(),
    );
  }
}
