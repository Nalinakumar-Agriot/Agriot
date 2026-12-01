import 'package:argiot/src/app/modules/expense/model/expense_edit_history_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses edit history and before/after changes', () {
    final response = ExpenseEditHistoryResponse.fromJson({
      'logs': [
        {
          'editor_name': 'Asha Devi',
          'edited_at': '2026-11-27T06:00:00Z',
          'changes': [
            {'field': 'Actual price', 'before': '100.00', 'after': '125.00'},
            {'field': 'Description', 'before': '', 'after': 'Seed purchase'},
          ],
        },
      ],
    });

    expect(response.logs, hasLength(1));
    expect(response.logs.single.editorName, 'Asha Devi');
    expect(response.logs.single.changes, hasLength(2));
    expect(response.logs.single.changes.first.before, '100.00');
    expect(response.logs.single.changes.first.after, '125.00');
    expect(response.logs.single.changes.last.before, '');
    expect(response.logs.single.changes.last.after, 'Seed purchase');
  });

  test('rejects a malformed logs response', () {
    expect(
      () => ExpenseEditHistoryResponse.fromJson({'logs': null}),
      throwsFormatException,
    );
  });
}
