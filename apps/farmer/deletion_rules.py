import re

from django.db.models import Q

from apps.farmer.models import CropSplit, LedgerTransaction


def _has_split_reference(value, split_id):
    if not value:
        return False
    split_id = re.escape(str(split_id))
    return bool(
        re.search(rf"CropSplit\s*#\s*{split_id}(?!\d)", value, re.IGNORECASE)
        or re.search(
            rf"Crop\s+Split\s+ID\s*:\s*{split_id}(?!\d)",
            value,
            re.IGNORECASE,
        )
    )


def crop_split_delete_block_reason(split):
    from apps.farmer.models import (
        FarmTask,
        FarmActivity,
        InventoryStockLog,
        LedgerTransaction,
    )

    if (split.stage or "").lower() == "sold" or any(
        str(batch.get("status", "")).lower() == "sold"
        for batch in (split.harvest_batches or [])
        if isinstance(batch, dict)
    ):
        return "This crop cannot be deleted because it has sales records."

    split_tag = f"CropSplit #{split.id}"
    if FarmTask.objects.filter(associated_split=split).exists():
        return (
            "This crop cannot be deleted because it has associated task records."
        )
    if InventoryStockLog.objects.filter(crop_split=split).exists():
        return (
            "This crop cannot be deleted because it has associated consumption "
            "records."
        )
    if FarmActivity.objects.filter(
        farm=split.farm,
        activity_type="Resource Consumption",
    ).filter(
        Q(notes__icontains=split_tag)
        | Q(asset_name__icontains=split_tag)
    ).exists():
        return (
            "This crop cannot be deleted because it has associated consumption "
            "records."
        )

    transactions = LedgerTransaction.objects.filter(
        farmer_id=split.farm.farmer_id,
    ).filter(
        Q(farm_id=split.farm_id)
        | Q(tags__icontains="CropSplit")
        | Q(tags__icontains="Crop Split ID:")
        | Q(description__icontains="CropSplit")
    ).values_list("tags", "description")
    if any(
        _has_split_reference(tags, split.id)
        or _has_split_reference(description, split.id)
        for tags, description in transactions
    ):
        return (
            "This crop cannot be deleted because it has associated expense "
            "or sales records."
        )
    return None


def farm_delete_block_reason(farm):
    from apps.farmer.models import (
        CropSplit,
        FarmTask,
        InventoryStockLog,
        FarmActivity,
        LedgerTransaction,
    )

    if CropSplit.objects.filter(farm=farm).exists():
        return (
            "This farm cannot be deleted because it contains crop segments."
        )
    if FarmTask.objects.filter(farm=farm).exists():
        return (
            "This farm cannot be deleted because it has associated task records."
        )
    if InventoryStockLog.objects.filter(farm=farm).exists():
        return (
            "This farm cannot be deleted because it has associated stock records."
        )
    if FarmActivity.objects.filter(
        farm=farm,
        activity_type="Resource Consumption",
    ).exists():
        return (
            "This farm cannot be deleted because it has associated consumption "
            "records."
        )

    transactions = LedgerTransaction.objects.filter(
        farmer_id=farm.farmer_id,
    ).filter(
        Q(farm_id=farm.id) | Q(tags__icontains=f"Farm ID: {farm.id}")
    ).filter(
        Q(status__in=["Cost", "Pending", "Paid", "Received", "Income", "Settled"])
        | Q(amount__lt=0)
        | Q(tags__icontains="Outflow")
        | Q(category__iexact="Sales")
        | Q(category__iexact="Harvest Trade")
    ).values_list("tags", "description", "farm_id")

    farm_reference = re.compile(
        rf"Farm\s+ID\s*:\s*{re.escape(str(farm.id))}(?!\d)",
        re.IGNORECASE,
    )
    if any(
        transaction_farm_id == farm.id
        or farm_reference.search(tags or "")
        or farm_reference.search(description or "")
        for tags, description, transaction_farm_id in transactions
    ):
        return (
            "This farm cannot be deleted because it has associated expense "
            "or sales records."
        )

    for split in CropSplit.objects.filter(farm=farm):
        if crop_split_delete_block_reason(split):
            return (
                "This farm cannot be deleted because it contains a crop with "
                "associated expense or sales records."
            )
    return None
def _matches_text_or_id(value, name_val, obj_id):
    if value is None:
        return False
    val_str = str(value).strip()
    if not val_str:
        return False
    if name_val and val_str.casefold() == name_val.casefold():
        return True
    if obj_id is not None and val_str == str(obj_id):
        return True
    return False


def _name_or_id_q(field, name_val, obj_id):
    query = Q()
    if name_val:
        query |= Q(**{f"{field}__iexact": name_val})
    if obj_id is not None:
        query |= Q(**{field: str(obj_id)})
    return query


def _json_list_contains(rows, key, name_val, obj_id):
    for entries in rows:
        if not isinstance(entries, list):
            continue
        for entry in entries:
            if isinstance(entry, dict):
                if _matches_text_or_id(entry.get(key), name_val, obj_id):
                    return True
            elif _matches_text_or_id(entry, name_val, obj_id):
                return True
    return False


def _blocked_message(label, name_val, context):
    return (
        f"{label} '{name_val}' is currently in use ({context}). "
        "You cannot delete this."
    )


def _check_crop_in_use(obj, name_val):
    from apps.farmer.models import Farm
    from apps.superadmin.models import CropBlueprint, DepotTerminal, MarketPriceIndex

    if (
        Farm.objects.filter(Q(crop=obj) | Q(crops=obj)).exists()
        or CropSplit.objects.filter(crop=obj).exists()
    ):
        return _blocked_message("Crop", name_val, "assigned to existing farms or crops")

    if name_val and (
        CropBlueprint.objects.filter(crop_name__iexact=name_val).exists()
        or MarketPriceIndex.objects.filter(crop_name__iexact=name_val).exists()
        or _json_list_contains(
            DepotTerminal.objects.values_list("available_crops", flat=True),
            "name",
            name_val,
            None,
        )
        or _json_list_contains(
            DepotTerminal.objects.values_list("custom_crops", flat=True),
            "name",
            name_val,
            None,
        )
        or LedgerTransaction.objects.filter(
            Q(tags__icontains="Inflow") | Q(amount__gt=0)
        ).filter(
            Q(category__iexact=name_val)
            | Q(category__istartswith=f"{name_val} (")
            | Q(category__istartswith=f"{name_val} - ")
        ).exists()
    ):
        return _blocked_message("Crop", name_val, "used in market, blueprint, or sales records")

    return None


def _check_crop_type_in_use(obj, name_val):
    from apps.farmer.models import Farm
    from apps.superadmin.models import Crop

    if Crop.objects.filter(crop_type=obj).exists() or Farm.objects.filter(crop_type=obj).exists():
        return _blocked_message("Crop Type", name_val, "used by existing crops or farms")
    return None


def _check_farm_field_in_use(field, label):
    def _checker(obj, name_val):
        from apps.farmer.models import Farm

        obj_id = getattr(obj, "id", None)
        if Farm.objects.filter(_name_or_id_q(field, name_val, obj_id)).exists():
            return _blocked_message(label, name_val, "used by existing farms")
        return None

    return _checker


def _check_farm_json_in_use(field, key, label):
    def _checker(obj, name_val):
        from apps.farmer.models import Farm

        obj_id = getattr(obj, "id", None)
        rows = Farm.objects.exclude(**{f"{field}__isnull": True}).exclude(**{field: []}).values_list(field, flat=True)
        if _json_list_contains(rows, key, name_val, obj_id):
            return _blocked_message(label, name_val, "used by existing farms")
        return None

    return _checker


def _check_split_field_in_use(field, label):
    def _checker(obj, name_val):
        obj_id = getattr(obj, "id", None)
        if CropSplit.objects.filter(_name_or_id_q(field, name_val, obj_id)).exists():
            return _blocked_message(label, name_val, "used by existing crops")
        return None

    return _checker


def _check_crop_quality_in_use(obj, name_val):
    obj_id = getattr(obj, "id", None)
    rows = CropSplit.objects.exclude(harvest_batches__isnull=True).exclude(harvest_batches=[]).values_list("harvest_batches", flat=True)
    if _json_list_contains(rows, "quality", name_val, obj_id):
        return _blocked_message("Crop Quality", name_val, "used in existing crop harvest records")
    return None


def _check_document_category_in_use(obj, name_val):
    from apps.farmer.models import Farm
    from apps.superadmin.models import Document

    obj_id = getattr(obj, "id", None)
    rows = Farm.objects.exclude(farm_documents__isnull=True).exclude(farm_documents=[]).values_list("farm_documents", flat=True)
    if _json_list_contains(rows, "type", name_val, obj_id) or Document.objects.filter(_name_or_id_q("category", name_val, obj_id)).exists():
        return _blocked_message("Document Category", name_val, "used by existing farms or documents")
    return None


def _check_doc_type_in_use(obj, name_val):
    from apps.farmer.models import FarmerCustomer, FarmerStaff
    from apps.superadmin.models import Document, DocumentCategory

    obj_id = getattr(obj, "id", None)
    in_staff = FarmerStaff.objects.filter(_name_or_id_q("document_type", name_val, obj_id)).exists()
    in_customer = FarmerCustomer.objects.filter(_name_or_id_q("document_type", name_val, obj_id)).exists()
    in_docs = Document.objects.filter(
        _name_or_id_q("category", name_val, obj_id) | _name_or_id_q("file_type", name_val, obj_id)
    ).exists()
    in_doc_cats = bool(name_val and DocumentCategory.objects.filter(document_type__iexact=name_val).exists())
    if in_staff or in_customer or in_docs or in_doc_cats:
        return _blocked_message("Document Type", name_val, "used by existing staff, customer, or document records")
    return None


def _check_customer_type_in_use(obj, name_val):
    from apps.farmer.models import FarmerCustomer

    if FarmerCustomer.objects.filter(customer_type=obj).exists():
        return _blocked_message("Customer Type", name_val, "assigned to existing customers")
    return None


def _check_expense_type_in_use(obj, name_val):
    obj_id = getattr(obj, "id", None)
    if LedgerTransaction.objects.filter(_name_or_id_q("category", name_val, obj_id)).exists():
        return _blocked_message("Expense Type", name_val, "used in existing expense or ledger records")
    return None


def _check_unit_in_use(obj, name_val):
    from apps.farmer.models import CropHarvestLoss, FarmerInventory
    from apps.superadmin.models import DepotTerminal, LogisticsWorker, MarketPriceIndex

    if not name_val:
        return None
    batch_rows = CropSplit.objects.exclude(harvest_batches__isnull=True).exclude(harvest_batches=[]).values_list("harvest_batches", flat=True)
    if (
        LedgerTransaction.objects.filter(unit__iexact=name_val).exists()
        or CropSplit.objects.filter(expected_yield_unit__iexact=name_val).exists()
        or _json_list_contains(batch_rows, "unit", name_val, None)
        or CropHarvestLoss.objects.filter(unit__iexact=name_val).exists()
        or FarmerInventory.objects.filter(Q(unit__iexact=name_val) | Q(rental_unit__iexact=name_val)).exists()
        or LogisticsWorker.objects.filter(wage_unit__iexact=name_val).exists()
        or MarketPriceIndex.objects.filter(unit__iexact=name_val).exists()
        or _json_list_contains(DepotTerminal.objects.values_list("available_crops", flat=True), "unit", name_val, None)
        or _json_list_contains(DepotTerminal.objects.values_list("custom_crops", flat=True), "unit", name_val, None)
    ):
        return _blocked_message("Unit", name_val, "used in existing farm, crop, expense, inventory, or market records")
    return None


def _check_task_category_in_use(obj, name_val):
    from apps.farmer.models import FarmTask
    from apps.superadmin.models import BlueprintStage

    if FarmTask.objects.filter(task_category=obj).exists() or (
        name_val and BlueprintStage.objects.filter(activity_type__iexact=name_val).exists()
    ):
        return _blocked_message("Task Category", name_val, "used in existing tasks or schedule stages")
    return None


def _check_task_priority_in_use(obj, name_val):
    from apps.farmer.models import FarmTask
    from apps.superadmin.models import BlueprintStage

    q = Q(priority_level=obj)
    if name_val:
        q |= Q(priority__iexact=name_val)
    if FarmTask.objects.filter(q).exists() or (
        name_val and BlueprintStage.objects.filter(priority_level__iexact=name_val).exists()
    ):
        return _blocked_message("Task Priority", name_val, "used in existing tasks or schedule stages")
    return None


def _check_inventory_category_in_use(obj, name_val):
    from apps.farmer.models import FarmerInventory
    from apps.superadmin.models import ProductType

    obj_id = getattr(obj, "id", None)
    q = _name_or_id_q("category", name_val, obj_id)
    if name_val and name_val.casefold() == "warehouse stock":
        q |= Q(category__iexact="Warehouse")
        product_type_names = list(ProductType.objects.values_list("name", flat=True))
        for pt_name in product_type_names:
            if pt_name:
                q |= Q(category__iexact=pt_name)
    if FarmerInventory.objects.filter(q).exists():
        return _blocked_message("Inventory Category", name_val, "used by existing inventory items")
    return None


def _check_storage_location_in_use(obj, name_val):
    from apps.farmer.models import FarmerInventory

    obj_id = getattr(obj, "id", None)
    if FarmerInventory.objects.filter(_name_or_id_q("location", name_val, obj_id)).exists():
        return _blocked_message("Storage Location", name_val, "used by existing inventory items")
    return None


def _check_inventory_type_in_use(obj, name_val):
    from apps.farmer.models import FarmerInventory
    from apps.superadmin.models import InventoryItem

    obj_id = getattr(obj, "id", None)
    if InventoryItem.objects.filter(product_type=obj).exists() or FarmerInventory.objects.filter(_name_or_id_q("category", name_val, obj_id)).exists():
        return _blocked_message("Inventory Type", name_val, "used by existing inventory items")
    return None


def _check_inventory_item_in_use(obj, name_val):
    from apps.farmer.models import FarmerInventory

    if name_val and FarmerInventory.objects.filter(item_name__iexact=name_val).exists():
        return _blocked_message("Inventory Item", name_val, "used by existing inventory stock")
    return None


def _check_designation_in_use(obj, name_val):
    from apps.farmer.models import FarmerStaff
    from apps.superadmin.models import LogisticsWorker, NearbyLocation

    if (
        FarmerStaff.objects.filter(designation=obj).exists()
        or (name_val and NearbyLocation.objects.filter(designation__iexact=name_val).exists())
        or (name_val and LogisticsWorker.objects.filter(designation__iexact=name_val).exists())
    ):
        return _blocked_message("Designation", name_val, "assigned to existing staff, workers, or locations")
    return None


def _check_service_class_in_use(obj, name_val):
    from apps.superadmin.models import NearbyLocation

    if name_val and NearbyLocation.objects.filter(service_class__iexact=name_val).exists():
        return _blocked_message("Location Type", name_val, "used by existing nearby locations")
    return None


def _check_worker_skill_in_use(obj, name_val):
    from apps.superadmin.models import LogisticsWorker

    if name_val and LogisticsWorker.objects.filter(specialty_skill__iexact=name_val).exists():
        return _blocked_message("Skill", name_val, "assigned to existing workers")
    return None


def _check_guideline_category_in_use(obj, name_val):
    from apps.superadmin.models import Guideline

    if Guideline.objects.filter(farming_section=obj).exists():
        return _blocked_message("Farming Section", name_val, "used by existing guidelines")
    return None


def _check_vendor_in_use(obj, name_val):
    from apps.farmer.models import FarmerInventory, FarmerOutstanding

    if (
        FarmerOutstanding.objects.filter(vendor=obj).exists()
        or LedgerTransaction.objects.filter(vendor=obj).exists()
        or FarmerInventory.objects.filter(vendor=obj).exists()
    ):
        return _blocked_message("Vendor", name_val, "has associated expenses, inventory, or outstanding balances")
    return None


def _check_customer_in_use(obj, name_val):
    from apps.farmer.models import FarmerOutstanding

    if FarmerOutstanding.objects.filter(customer=obj).exists():
        return _blocked_message("Customer", name_val, "has associated invoices or outstanding records")
    if name_val:
        if LedgerTransaction.objects.filter(
            farmer_id=obj.farmer_id,
            description__iexact=name_val,
        ).filter(Q(tags__icontains="Inflow") | Q(amount__gt=0)).exists():
            return _blocked_message("Customer", name_val, "has associated sales records")
        batch_rows = CropSplit.objects.filter(farm__farmer_id=obj.farmer_id).exclude(harvest_batches__isnull=True).exclude(harvest_batches=[]).values_list("harvest_batches", flat=True)
        if _json_list_contains(batch_rows, "sold_to", name_val, None):
            return _blocked_message("Customer", name_val, "has associated crop sales records")
    return None


def _check_hardware_class_in_use(obj, name_val):
    from apps.superadmin.models import RentalEquipment

    if name_val and RentalEquipment.objects.filter(hardware_class__iexact=name_val).exists():
        return _blocked_message("Hardware Class", name_val, "used by existing rental equipment")
    return None


def _check_schedule_activity_in_use(obj, name_val):
    from apps.farmer.models import FarmActivity
    from apps.superadmin.models import BlueprintStage

    if name_val and (
        BlueprintStage.objects.filter(activity_type__iexact=name_val).exists()
        or FarmActivity.objects.filter(activity_type__iexact=name_val).exists()
    ):
        return _blocked_message("Schedule Activity", name_val, "used by existing schedule stages or farm activities")
    return None


def _check_sales_deduction_in_use(obj, name_val):
    if name_val and LedgerTransaction.objects.filter(
        tags__icontains="Linked Sale #",
        category__iexact=name_val,
    ).exists():
        return _blocked_message("Sales Deduction", name_val, "used in existing sales records")
    return None


def _check_harvesting_frequency_in_use(obj, name_val):
    if name_val and CropSplit.objects.filter(harvest_type__iexact=name_val).exists():
        return _blocked_message("Harvesting Frequency", name_val, "used by existing crops")
    return None


MASTER_DELETE_CHECKERS = {
    "crop": _check_crop_in_use,
    "crop_type": _check_crop_type_in_use,
    "soil_type": _check_farm_field_in_use("soil_type", "Soil Type"),
    "irrigation_type": _check_farm_field_in_use("irrigation_type", "Irrigation Type"),
    "water_source": _check_farm_json_in_use("water_sources", "type", "Water Source"),
    "electricity_type": _check_farm_json_in_use("electricity_details", "type", "Electricity Type"),
    "farming_type": _check_farm_field_in_use("farming_type", "Farming Type"),
    "fencing_type": _check_farm_field_in_use("fencing_type", "Fencing Type"),
    "maintenance_schedule": _check_farm_field_in_use("fencing_maintenance_schedule", "Maintenance Schedule"),
    "health_indicator": _check_farm_field_in_use("health_indicator", "Health Indicator"),
    "document_type": _check_document_category_in_use,
    "doc_type": _check_doc_type_in_use,
    "staff_document_type": _check_doc_type_in_use,
    "crop_category": _check_split_field_in_use("crop_category", "Crop Category"),
    "crop_pattern": _check_split_field_in_use("crop_pattern", "Crop Pattern"),
    "crop_variety": _check_split_field_in_use("crop_variety", "Crop Variety"),
    "crop_quality": _check_crop_quality_in_use,
    "customer_type": _check_customer_type_in_use,
    "cust_type": _check_customer_type_in_use,
    "expense_type": _check_expense_type_in_use,
    "unit": _check_unit_in_use,
    "expense_unit": _check_unit_in_use,
    "wage_unit": _check_unit_in_use,
    "product_unit": _check_unit_in_use,
    "task_category": _check_task_category_in_use,
    "task_priority": _check_task_priority_in_use,
    "inventory_category": _check_inventory_category_in_use,
    "category": _check_inventory_category_in_use,
    "storage_location": _check_storage_location_in_use,
    "location": _check_storage_location_in_use,
    "inventory_type": _check_inventory_type_in_use,
    "inventory_item": _check_inventory_item_in_use,
    "designation": _check_designation_in_use,
    "service_class": _check_service_class_in_use,
    "worker_skill": _check_worker_skill_in_use,
    "skill": _check_worker_skill_in_use,
    "guideline_category": _check_guideline_category_in_use,
    "vendor": _check_vendor_in_use,
    "customer": _check_customer_in_use,
    "hardware_class": _check_hardware_class_in_use,
    "schedule_activity": _check_schedule_activity_in_use,
    "sales_deduction": _check_sales_deduction_in_use,
    "harvesting_frequency": _check_harvesting_frequency_in_use,
}


def master_item_delete_block_reason(item_type, obj, name_val=None):
    """Return a human-readable block reason if a master/dropdown option is in use, else None."""
    if not obj or not item_type:
        return None
    checker = MASTER_DELETE_CHECKERS.get(item_type)
    if not checker:
        return None
    resolved_name = (
        name_val
        or getattr(obj, "name", None)
        or getattr(obj, "vendor_name", None)
        or str(obj)
    )
    resolved_name = str(resolved_name).strip()
    return checker(obj, resolved_name)