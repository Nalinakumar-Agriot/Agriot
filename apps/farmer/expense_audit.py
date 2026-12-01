import re
from decimal import Decimal
from pathlib import PurePosixPath

from apps.farmer.models import ExpenseEditLog


def is_expense(item):
    return item.amount < 0 or item.status in {'Cost', 'Paid'}


def expense_snapshot(item):
    document = item.document
    crop = re.search(r'CropSplit\s*#(\d+)|Crop Split ID:\s*(\d+)', item.tags or '', re.IGNORECASE)

    def amount(value):
        return format(Decimal(str(value or 0)), '.2f')

    return {
        'Date': item.close_date.isoformat() if item.close_date else '',
        'Description': item.description,
        'Category': item.category,
        'Status': item.status,
        'Farm land': f'{item.farm.land_name} (#{item.farm_id})' if item.farm else '',
        'Crop split': f'#{next(group for group in crop.groups() if group)}' if crop else '',
        'Vendor': f'{item.vendor.vendor_name} (#{item.vendor_id})' if item.vendor else '',
        'Actual price': amount(abs(item.amount)),
        'Paid amount': amount(item.paid_amount),
        'Outstanding balance': amount(item.balance_due),
        'Payment channel': item.payment_method or '',
        'Quantity': amount(item.quantity) if item.quantity is not None else '',
        'Unit': item.unit or '',
        'Recurring expense': 'Yes' if item.is_recurring else 'No',
        'Repeat cycle': item.repeat_cycle or '',
        'Reminder type': item.reminder_type or '',
        'Reminder date': item.reminder_custom_date.isoformat() if item.reminder_custom_date else '',
        'Receipt': PurePosixPath(document.file.name).name if document and document.file else '',
        'Receipt type': document.category if document else '',
    }


def record_expense_edit(item, editor, before):
    changes = [
        {'field': field, 'before': old, 'after': new}
        for field, new in expense_snapshot(item).items()
        if (old := before[field]) != new
    ]
    if changes:
        editor_name = editor.get_full_name().strip() or editor.get_username()
        ExpenseEditLog.objects.create(
            expense=item, editor=editor, editor_name=editor_name[:255], changes=changes,
        )
