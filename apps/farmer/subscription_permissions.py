from rest_framework.exceptions import APIException, NotAuthenticated
from rest_framework.permissions import BasePermission


class SubscriptionRequiredError(APIException):
    status_code = 403
    default_detail = {
        'detail': (
            'An active, paid subscription is required to create records. '
            'Subscribe or renew your plan and try again.'
        ),
        'subscription_required': True,
    }
    default_code = 'subscription_required'


class SubscriptionRequiredForCreate(BasePermission):
    message = 'An active, paid subscription is required to create records.'

    def has_permission(self, request, view):
        if not is_subscription_create_request(request, view):
            return True

        if not request.user or not request.user.is_authenticated:
            raise NotAuthenticated()

        from apps.farmer.api_views import get_farmer_profile
        from apps.superadmin.subscription_utils import get_active_paid_subscription

        farmer = get_farmer_profile(request.user)
        subscription = (
            get_active_paid_subscription(farmer)
            if farmer is not None
            else None
        )
        if subscription is None or subscription.package is None:
            raise SubscriptionRequiredError()
        return True


def is_subscription_create_request(request, view):
    if request.method.upper() != 'POST':
        return False

    action = getattr(view, 'action', None)
    if action in {
        'create',
        'advance',
        'finalize_harvest',
        'sell',
        'stock_log',
        'bulk_update',
        'execute_paycheck',
        'bulk_execute_paycheck',
        'pay',
        'add_invoice',
    }:
        return True

    path = request.path_info.lower().strip('/')
    segments = [part for part in path.split('/') if part]
    if segments[:2] == ['api', 'farmer']:
        segments = segments[2:]
    if not segments:
        return False

    if any(part.startswith('quick-add-') for part in segments):
        return True

    route = '/'.join(segments)
    if route in {
        'farms',
        'sales/create',
        'farms/sell_crop_split',
        'farms/upload-document',
        'inventory/harvest-loss',
        'inventory/stock_log',
        'outstanding/add_invoice',
        'dropdowns/customer-types',
    }:
        return True

    if segments[0] == 'crop-splits' and segments[-1] in {
        'advance',
        'finalize-harvest',
        'finalize_harvest',
        'sell',
    }:
        return True
    if segments[0] == 'yield' and segments[-1] in {
        'advance',
        'finalize-harvest',
        'finalize_harvest',
    }:
        return True
    if segments[0] == 'outstanding' and segments[-1] == 'pay':
        return True
    return segments == ['attendance', 'bulk_update']


def apply_subscription_create_permission(view_module):
    from rest_framework.views import APIView

    for view_class in vars(view_module).values():
        if (
            not isinstance(view_class, type)
            or view_class.__module__ != view_module.__name__
            or not issubclass(view_class, APIView)
        ):
            continue

        permissions = list(view_class.permission_classes)
        if SubscriptionRequiredForCreate not in permissions:
            view_class.permission_classes = (
                *permissions,
                SubscriptionRequiredForCreate,
            )
