from decimal import Decimal, InvalidOperation


def parse_acres(value):
    if value is None:
        return None
    try:
        acres = Decimal(str(value).strip())
    except (InvalidOperation, TypeError, ValueError):
        return None
    return acres if acres.is_finite() else None


def parse_package_acre_limit(value):
    if value is None:
        return None
    normalized = str(value).strip()
    if not normalized or normalized.lower() == 'unlimited':
        return None

    acres = parse_acres(normalized)
    if acres is None or acres < 0:
        raise ValueError('The subscription acreage limit is invalid.')
    return acres


def format_acres(value):
    formatted = format(value, 'f')
    if '.' in formatted:
        formatted = formatted.rstrip('0').rstrip('.')
    return formatted or '0'


def active_farms_for_farmer(farmer):
    from apps.farmer.models import Farm

    return (
        Farm.objects.filter(farmer=farmer)
        .exclude(health_indicator__iexact='Inactive')
        .exclude(notes__icontains='[INACTIVE]')
        .exclude(notes__icontains='[DOWNGRADE_INACTIVE]')
    )


def active_crop_splits_for_farmer(farmer):
    from apps.farmer.models import CropSplit

    return CropSplit.objects.filter(
        farm__in=active_farms_for_farmer(farmer),
    ).filter(CropSplit.active_condition())


def total_farmer_farm_acres(farmer, *, exclude_farm_id=None):
    farms = active_farms_for_farmer(farmer)
    if exclude_farm_id is not None:
        farms = farms.exclude(pk=exclude_farm_id)

    total = Decimal('0')
    for farm in farms:
        acres = parse_acres(farm.total_area)
        if acres is None or acres < 0:
            raise ValueError('An existing farm has invalid acreage.')
        total += acres
    return total


def allocated_crop_acres(farm, *, exclude_split_id=None):
    splits = farm.splits.exclude(stage__iexact='Inactive')
    if exclude_split_id is not None:
        splits = splits.exclude(pk=exclude_split_id)

    total = Decimal('0')
    for split in splits:
        acres = split.acreage
        if acres is None or not acres.is_finite() or acres <= 0:
            raise ValueError('An existing crop split has invalid acreage.')
        total += acres
    return total
