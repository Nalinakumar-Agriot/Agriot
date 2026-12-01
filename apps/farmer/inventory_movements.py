from datetime import date
from decimal import Decimal, InvalidOperation

from django.db import transaction
from django.utils import timezone

from apps.farmer.inventory_consumption import inventory_kind
from apps.farmer.models import FarmerInventory, InventoryStockLog


CHECKED_OUT_STATUSES = {'Booked', 'Rented'}
MAINTENANCE_STATUSES = {'Maintenance', 'Needs Repair', 'In Maintenance'}


def inventory_status_options(item, kind=None):
    if kind is None:
        kind = inventory_kind(item)
    if kind == 'machinery' and item.status in CHECKED_OUT_STATUSES | MAINTENANCE_STATUSES:
        return ['Available']
    return [status for status in ('Available', 'Booked', 'Maintenance') if status != item.status]


def checkout_logs(queryset):
    return queryset.filter(action='remove', farm__isnull=True, crop_split__isnull=True).exclude(notes__startswith='Used in Farm:')


def validate_machinery_status_edit(item, new_status):
    if new_status and new_status != item.status and (
        item.status in CHECKED_OUT_STATUSES or new_status in CHECKED_OUT_STATUSES
    ) and inventory_kind(item) == 'machinery':
        raise ValueError('Use Inventory Out / In to check out or return this machine.')


def returnable_quantity(out_log):
    returned = sum((Decimal(str(log.quantity)) for log in out_log.return_logs.all()), Decimal(0))
    return max(Decimal(0), Decimal(str(out_log.quantity)) - returned)


def parse_quantity(value, *, whole=False):
    try:
        qty = Decimal(str(value))
        if qty.is_finite() and qty > 0 and qty <= Decimal('1e15') and (not whole or qty == qty.to_integral_value()):
            return qty
    except (InvalidOperation, ValueError):
        pass
    raise ValueError('Enter a positive whole number of tools.' if whole else 'Enter a valid positive quantity.')


@transaction.atomic
def record_movement(profile, item_id, action, *, quantity=None, out_log_id=None, notes='', log_date=None):
    if profile is None or action not in ('add', 'remove'):
        raise ValueError('Choose a valid inventory action.')
    item = FarmerInventory.objects.select_for_update().get(pk=item_id, farmer=profile)
    kind = inventory_kind(item)
    before = Decimal(str(item.quantity or 0))
    after = before
    out_log = None
    status_before = item.status
    try:
        log_date = date.fromisoformat(log_date) if log_date else timezone.localdate()
    except (TypeError, ValueError):
        raise ValueError('Enter a valid log date.') from None

    if out_log_id not in (None, ''):
        if action != 'add':
            raise ValueError('An Out reference can only be used for a return.')
        out_log = checkout_logs(item.stock_logs).filter(pk=out_log_id).first()
        if out_log is None:
            raise ValueError('Select an Out record for this item.')

    if kind == 'machinery':
        if quantity not in (None, ''):
            parse_quantity(quantity)
        if action == 'remove':
            if item.status in CHECKED_OUT_STATUSES:
                raise ValueError('This machine is unavailable for checkout.')
            if item.status in MAINTENANCE_STATUSES:
                raise ValueError('Set this machine to Available after maintenance before booking it.')
            item.status = 'Booked'
        else:
            if item.status not in CHECKED_OUT_STATUSES:
                raise ValueError('This machine is not currently checked out.')
            active_out = checkout_logs(item.stock_logs).order_by('-created_at', '-pk').first()
            if active_out and active_out.return_logs.exists():
                active_out = None
            if out_log and out_log != active_out:
                raise ValueError('Select the current machinery checkout.')
            out_log = active_out
            item.status = 'Available'
        qty = Decimal(0)
        item.save(update_fields=['status'])
    else:
        if action == 'add' and kind == 'tools' and out_log is None:
            raise ValueError('Return tools from an existing Out record on the Out / In page.')
        remaining = returnable_quantity(out_log) if out_log else None
        qty = remaining if out_log and quantity in (None, '') else quantity
        qty = parse_quantity(qty, whole=kind == 'tools')
        if action == 'remove':
            if qty > before:
                raise ValueError(f'Only {before:g} {item.unit} available in stock.')
            after -= qty
        else:
            if remaining is not None and qty > remaining:
                raise ValueError(f'Only {remaining:g} {item.unit} remain to be returned. Over-return is not allowed.')
            after += qty
        if float(after) == float(before):
            raise ValueError('This quantity is too small to change the stock balance.')
        item.quantity = float(after)
        item.save(update_fields=['quantity'])

    if kind == 'machinery':
        notes = f'{status_before} → {item.status}' + (f' | {notes}' if notes else '')
    InventoryStockLog.objects.create(
        inventory=item, action=action, quantity=float(qty), returned_from=out_log,
        qty_before=float(before), qty_after=float(after), notes=notes, log_date=log_date,
    )
    return item


@transaction.atomic
def change_inventory_status(profile, item_id, status):
    item = FarmerInventory.objects.select_for_update().get(pk=item_id, farmer=profile)
    if item.status == status:
        return item
    if inventory_kind(item) == 'machinery':
        if status == 'Booked':
            return record_movement(profile, item_id, 'remove')
        if item.status in CHECKED_OUT_STATUSES:
            if status != 'Available':
                raise ValueError('Return this machine before changing its status.')
            return record_movement(profile, item_id, 'add')
        if status == 'Rented':
            raise ValueError('Use Booked to check out this machine.')
    item.status = status
    item.save(update_fields=['status'])
    return item
