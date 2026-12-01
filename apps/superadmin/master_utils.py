from django.db import IntegrityError, transaction
from django.http import JsonResponse


def normalize_master_name(name):
    """Normalize input name by stripping leading/trailing whitespace and collapsing multiple spaces."""
    if not name:
        return ""
    return " ".join(str(name).strip().split())


def get_or_reactivate_master(model, *, name, defaults=None):
    """
    Return a case-insensitive master-data match.
    If the record does not exist, create it with created=True.
    If the record exists but was inactive, reactivate it with created=True.
    If the record already exists and is active, return created=False (duplicate).
    """
    defaults = defaults or {}
    clean_name = normalize_master_name(name)
    obj = model.objects.filter(name__iexact=clean_name).first()
    created = False

    if obj is None:
        try:
            with transaction.atomic():
                obj = model.objects.create(name=clean_name, **defaults)
                created = True
        except IntegrityError:
            obj = model.objects.filter(name__iexact=clean_name).first()
            if obj is None:
                raise
    else:
        if hasattr(obj, "is_active") and not obj.is_active:
            obj.is_active = True
            obj.save(update_fields=["is_active"])
            created = True

    return obj, created


def duplicate_master_response(label, existing_obj, name_field='name'):
    """Return a standard JSON response when a duplicate master record is detected."""
    existing_name = getattr(existing_obj, name_field, str(existing_obj)) if existing_obj else label
    existing_id = getattr(existing_obj, 'id', None) if existing_obj else None
    return JsonResponse({
        'success': False,
        'error': f"{label} '{existing_name}' already exists. Please select it from the suggestions.",
        'is_duplicate': True,
        'existing_id': existing_id,
        'existing_name': existing_name
    })
