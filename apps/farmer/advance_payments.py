from decimal import Decimal, InvalidOperation

from .models import StaffAdvance, StaffPayroll


CENT = Decimal("0.01")


def parse_recovery_amount(value, *, default=None):
    if value in (None, ""):
        return default
    try:
        amount = Decimal(str(value))
    except (InvalidOperation, TypeError, ValueError) as exc:
        raise ValueError("Advance payment must be a valid amount.") from exc
    if not amount.is_finite() or amount < 0:
        raise ValueError("Advance payment must be a finite non-negative amount.")
    if amount != amount.quantize(CENT):
        raise ValueError("Advance payment cannot have more than two decimal places.")
    return amount


def summarize_staff_advances(staff_id, advances=None):
    if advances is None:
        advances = list(
            StaffAdvance.objects.filter(staff_id=staff_id).order_by("date", "id")
        )
    else:
        advances = sorted(advances, key=lambda advance: (advance.date, advance.pk))

    payrolls = StaffPayroll.objects.filter(
        staff_id=staff_id,
        advance_deduction__gt=0,
    ).order_by("paid_on", "id")
    return summarize_advance_payments(advances, payrolls)


def summarize_advance_payments(advances, payrolls):
    advances = sorted(advances, key=lambda advance: (advance.date, advance.pk))
    summaries = {
        advance.pk: {
            "total_paid_amount": Decimal("0.00"),
            "remaining_balance": advance.amount.quantize(CENT),
            "payment_history": [],
        }
        for advance in advances
    }

    for payroll in payrolls:
        remaining_payment = payroll.advance_deduction.quantize(CENT)
        for advance in advances:
            if advance.date and advance.date > payroll.paid_on:
                continue
            summary = summaries[advance.pk]
            balance = summary["remaining_balance"]
            if balance <= 0 or remaining_payment <= 0:
                continue

            allocation = min(balance, remaining_payment).quantize(CENT)
            summary["total_paid_amount"] += allocation
            summary["remaining_balance"] -= allocation
            summary["payment_history"].append({
                "id": f"payroll-{payroll.pk}-advance-{advance.pk}",
                "amount": allocation,
                "payment_date": payroll.paid_on,
                "payment_method": payroll.payment_method,
                "status": "completed",
                "payroll_id": payroll.pk,
            })
            remaining_payment -= allocation
            if remaining_payment <= 0:
                break

    return summaries


def validate_recovery_amount(value, available):
    amount = parse_recovery_amount(value, default=available)
    if amount is None:
        amount = available
    if amount > available:
        raise ValueError(
            f"Advance deduction cannot exceed the outstanding balance of ₹{available:.2f}."
        )
    return amount


def outstanding_advance_total(advances, summaries, *, payment_date=None):
    return sum(
        (
            summaries[advance.pk]["remaining_balance"]
            for advance in advances
            if payment_date is None or not advance.date or advance.date <= payment_date
        ),
        Decimal("0.00"),
    ).quantize(CENT)
