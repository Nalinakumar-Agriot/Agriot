import 'package:flutter_test/flutter_test.dart';
import 'package:argiot/src/app/modules/manager/controller/payroll_controller.dart';
import 'package:argiot/src/app/modules/manager/model/payroll_model.dart';

void main() {
  group('PayrollController advance amount limit', () {
    test('allows zero and the exact pending balance', () {
      expect(PayrollController.isAdvanceAmountWithinLimit(0, 0), isTrue);
      expect(PayrollController.isAdvanceAmountWithinLimit(25.5, 25.5), isTrue);
    });

    test('rejects amounts above the balance and invalid amounts', () {
      expect(
        PayrollController.isAdvanceAmountWithinLimit(25.51, 25.5),
        isFalse,
      );
      expect(
        PayrollController.isAdvanceAmountWithinLimit(-0.01, 25.5),
        isFalse,
      );
      expect(
        PayrollController.isAdvanceAmountWithinLimit(double.infinity, 25.5),
        isFalse,
      );
    });
  });

  group('PayrollRecord.fromJson', () {
    Map<String, dynamic> payrollJson(Object? presentDays) => {
      'id': 1,
      'employee_name': 'Test employee',
      'month': 'NOVEMBER 2026',
      'base_rate': '500.00',
      'present_days': presentDays,
      'absent_days': 0,
      'advance_deduction': '0.00',
      'incentives': '0.00',
      'net_pay': '500.00',
      'payment_method': 'Hard Cash Handout',
      'paid_on': '2026-11-27',
      'staff': 1,
    };

    test('parses fractional present days returned as a decimal string', () {
      final payroll = PayrollRecord.fromJson(payrollJson('1.5'));

      expect(payroll.presentDays, 1.5);
    });

    test('parses present days returned as a number', () {
      final payroll = PayrollRecord.fromJson(payrollJson(2));

      expect(payroll.presentDays, 2.0);
    });

    test('rejects invalid present day values', () {
      expect(
        () => PayrollRecord.fromJson(payrollJson('unknown')),
        throwsFormatException,
      );
    });
  });

  test('parses pending payout summaries and attendance records', () {
    final response = PendingPayoutResponse.fromJson({
      'pending_payout_amount': '750.00',
      'pending_payout_count': 2,
      'pending_payouts': [
        {
          'id': 1,
          'date': '2026-11-26',
          'status': 'P',
          'days_value': 1,
          'earned': 500,
        },
        {
          'id': 2,
          'date': '2026-11-25',
          'status': 'H',
          'days_value': '0.5',
          'earned': '250.00',
        },
      ],
    });

    expect(response.totalAmount, 750);
    expect(response.records, hasLength(2));
    expect(response.records.last.daysValue, 0.5);
    expect(response.records.last.earned, 250);
  });
}
