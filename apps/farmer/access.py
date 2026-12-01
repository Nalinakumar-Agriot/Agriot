"""Server-side module permissions for the active farm workspace."""
from functools import wraps
from django.http import JsonResponse


MODULE_ALIASES = {
    'Dashboard': {'Dashboard', 'Dashboards', 'IOT Admin'},
    'Farms': {'Farms', 'Farms & Crop Splits', 'Land'},
    'Market & Resources Hub': {'Market & Resources Hub', 'Market'},
    'Task': {'Task', 'Tasks', 'Task Management', 'Work'},
    'Sales': {'Sales', 'Financials & Sales', 'Finance'},
    'Inventory': {'Inventory', 'Resource Consumption', 'Assets'},
    'Expenses': {'Expenses', 'Expense', 'Outstanding', 'Outstanding Liabilities', 'Financials & Sales', 'Finance'},
    'Employee': {'Employee', 'Employees', 'Employee Management', 'Employee Shifts', 'Staff'},
    'Reports': {'Reports', 'Analytics'},
    'Smart Farming Guide': {'Smart Farming Guide', 'Guidelines'},
    'My Documents': {'My Documents', 'Documents'},
    'Users Management': {'Users Management', 'Team Accounts', 'Team'},
}


def subscription_modules(farmer):
    from apps.superadmin.models import Subscription
    subscription = Subscription.objects.filter(
        farmer=farmer, subscription_status='active'
    ).select_related('package').order_by('-id').first()
    if not subscription or not subscription.package:
        return set()
    package_modules = set(subscription.package.modules or [])
    allowed = set()
    for module, aliases in MODULE_ALIASES.items():
        if package_modules.intersection(aliases):
            allowed.add(module)
    return allowed


def available_manager_permissions(farmer):
    return [module for module in MODULE_ALIASES if module in subscription_modules(farmer)]


def normalized_manager_permissions(farmer, requested, all_modules=False):
    available = set(available_manager_permissions(farmer))
    if all_modules:
        return ['ALL']
    return [permission for permission in requested if permission in available]


MODULE_ROUTE_PRIORITY = (
    ('Dashboard', 'farmer-dashboard'),
    ('Farms', 'farmer-farms'),
    ('Inventory', 'farmer-inventory'),
    ('Sales', 'farmer-financials'),
    ('Task', 'farmer-tasks'),
    ('Reports', 'farmer-reports'),
    ('Expenses', 'farmer-expenses'),
    ('Employee', 'farmer-employee'),
    ('Market & Resources Hub', 'farmer-market'),
    ('Smart Farming Guide', 'farmer-guidelines'),
    ('My Documents', 'farmer-documents'),
    ('Users Management', 'farmer-user'),
)


def get_default_workspace_url(request):
    """Return the redirect URL for the first module the active workspace can access."""
    for mod, route_name in MODULE_ROUTE_PRIORITY:
        if can_access_module(request, mod):
            return route_name
    return 'farmer-profile'


def can_access_module(request, module):
    from apps.farmer.workspaces import resolve_workspace
    farmer, staff = resolve_workspace(request)
    if farmer is None:
        return False
    if staff is None:  # Owner access remains governed by their subscription.
        return module in subscription_modules(farmer)
    available = subscription_modules(farmer)
    if module not in available:
        return False
    permissions = set(staff.permissions or [])
    if 'ALL' in permissions:
        return True
    aliases = MODULE_ALIASES.get(module, {module})
    return bool(permissions.intersection(aliases))


def denied_module_response(request, module):
    from django.contrib import messages
    from django.shortcuts import redirect
    from django.urls import reverse
    from apps.farmer.workspaces import resolve_workspace
    from apps.superadmin.subscription_utils import get_farmer_subscription_details

    farmer, staff = resolve_workspace(request)
    sub_info = get_farmer_subscription_details(farmer) if farmer else None
    has_no_plan = bool(sub_info and sub_info.get('has_no_plan'))
    is_expired = bool(sub_info and sub_info.get('is_expired'))

    if has_no_plan:
        if staff:
            message = 'No active subscription plan is active for this farm. Please contact the farm owner to buy a plan.'
            redirect_url = reverse('farmer-profile')
        else:
            message = 'You do not have an active subscription plan yet. Please buy a plan from your Profile to unlock all modules.'
            redirect_url = f"{reverse('farmer-profile')}#subscription"
    elif is_expired:
        if staff:
            message = "The farm owner's subscription plan has expired. Please contact the farm owner to renew the plan."
            redirect_url = reverse('farmer-profile')
        else:
            message = 'Your subscription plan has expired. Please renew or buy a plan from your Profile to restore full access.'
            redirect_url = f"{reverse('farmer-profile')}#subscription"
    else:
        message = f'You do not have access to the {module} module.'
        redirect_url = None

    if request.headers.get('x-requested-with') == 'XMLHttpRequest' or (
        request.content_type and 'application/json' in request.content_type
    ):
        payload = {'success': False, 'error': message}
        if has_no_plan or is_expired:
            payload['has_no_plan'] = has_no_plan
            payload['expired'] = is_expired
            payload['redirect_url'] = redirect_url
        return JsonResponse(payload, status=403)

    try:
        if has_no_plan or is_expired:
            messages.warning(request, message)
        else:
            messages.error(request, message)
    except Exception:
        pass

    if redirect_url:
        return redirect(redirect_url)

    target = get_default_workspace_url(request)
    if target and target != 'farmer-dashboard':
        return redirect(target)
    elif target == 'farmer-dashboard' and module != 'Dashboard':
        return redirect('farmer-dashboard')

    return redirect('farmer-profile')


def require_module_access(module):
    """View decorator to enforce module access permissions."""
    def decorator(view_func):
        @wraps(view_func)
        def _wrapped_view(request, *args, **kwargs):
            if not can_access_module(request, module):
                return denied_module_response(request, module)
            return view_func(request, *args, **kwargs)
        return _wrapped_view
    return decorator
