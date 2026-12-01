import 'package:argiot/src/app/modules/manager/model/advance_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses advance description and attachment name', () {
    final advance = AdvanceRecord.fromJson({
      'id': 12,
      'amount': '250.00',
      'date': '2025-03-04',
      'payment_method': 'Instant UPI',
      'is_paid': false,
      'staff': 3,
      'staff_name': 'Test employee',
      'description': 'Travel advance',
      'document_file': 'https://example.test/advance_documents/receipt.pdf',
    });

    expect(advance.description, 'Travel advance');
    expect(advance.documentFileName, 'receipt.pdf');
    expect(advance.totalPaidAmount, '0.00');
    expect(advance.remainingBalance, '250.00');
    expect(advance.paymentStatus, 'Pending');
    expect(advance.paymentHistory, isEmpty);
  });

  test('parses partial recovery totals and payroll history', () {
    final advance = AdvanceRecord.fromJson({
      'id': 12,
      'amount': '50.00',
      'date': '2026-01-01',
      'payment_method': 'Cash',
      'is_paid': false,
      'staff': 3,
      'total_paid_amount': '25.00',
      'remaining_balance': '25.00',
      'payment_status': 'Partially Paid',
      'payment_history': [
        {
          'id': 'payroll-8-advance-12',
          'amount': '25.00',
          'payment_date': '2026-02-01',
          'payment_method': 'Bank Transfer',
          'status': 'completed',
          'payroll_id': 8,
        },
      ],
    });

    expect(advance.totalPaidAmountDouble, 25);
    expect(advance.remainingBalanceDouble, 25);
    expect(advance.paymentStatus, 'Partially Paid');
    expect(advance.paymentHistory.single.payrollId, 8);
    expect(advance.paymentHistory.single.amountDouble, 25);
  });
}
