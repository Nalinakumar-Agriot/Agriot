from django.conf import settings
import json, os

def my_setting(request):
    from auth.portals import is_admin_user
    return {'MY_SETTING': settings, 'is_admin_portal_user': is_admin_user(request.user)}

def language_code(request):
    return {"LANGUAGE_CODE": getattr(request, "LANGUAGE_CODE", getattr(settings, "LANGUAGE_CODE", "en"))}

def get_cookie(request):
    return {"COOKIES": request.COOKIES}

# Add the 'ENVIRONMENT' setting to the template context
def environment(request):
    return {'ENVIRONMENT': settings.ENVIRONMENT}

# config/context_processors.py

def menu_data(request):
    """
    Loads the correct vertical_menu.json based on the current URL prefix.

    URL prefix rules:
      /admin/* or /admin-panel/* → superadmin menu JSON
      baseurl / or /farmer/* or anything else → farmer menu JSON

    We use request.path instead of user.role because:
    - At login the user may not be authenticated yet.
    - The farmer app and superadmin app are served on separate URL namespaces.
    """

    path = request.path  # e.g. "/admin/dashboard/" or "/dashboard/"
    base_dir = str(settings.BASE_DIR)

    is_admin_path = path.startswith('/admin/') or path.startswith('/admin-panel/')

    if is_admin_path:
        json_path = os.path.join(
            base_dir,
            'templates',
            'layout',
            'partials',
            'menu',
            'superadmin',
            'json',
            'vertical_menu.json',
        )
    else:
        json_path = os.path.join(
            base_dir,
            'templates',
            'layout',
            'partials',
            'menu',
            'farmer',
            'json',
            'vertical_menu.json',
        )

    try:
        with open(json_path, 'r', encoding='utf-8') as f:
            menu = json.load(f)

        if not is_admin_path and request.user.is_authenticated:
            from apps.superadmin.models import Subscription
            try:
                # Determine effective farmer profile (Direct Farmer or Manager/Staff under Farmer)
                farmer_profile = None
                staff_profile = None

                from apps.farmer.workspaces import resolve_workspace
                farmer_profile, staff_profile = resolve_workspace(request)

                if farmer_profile:
                    active_sub = Subscription.objects.filter(
                        farmer=farmer_profile,
                        subscription_status='active'
                    ).order_by('-id').first()

                    if active_sub and active_sub.package:
                        allowed_modules = active_sub.package.modules or []

                        MODULE_MAPPING = {
                            # Legacy package names support
                            'Farms & Crop Splits': ['Farms'],
                            'Resource Consumption': ['Inventory'],
                            'Outstanding Liabilities': ['Outstanding', 'Expenses', 'Expense'],
                            'Employee Shifts': ['Employee Management', 'Employee', 'Employees'],
                            'Team Accounts': ['Users Management'],
                            'Sales Records (Legacy)': [],
                            
                            # New package names (matching menu exactly)
                            'Dashboard': ['Dashboard', 'Dashboards'],
                            'Dashboards': ['Dashboard', 'Dashboards'],
                            'Farms': ['Farms'],
                            'Market & Resources Hub': ['Market & Resources Hub'],
                            'Task': ['Task', 'Task Management', 'Tasks'],
                            'Tasks': ['Task', 'Task Management', 'Tasks'],
                            'Task Management': ['Task', 'Task Management', 'Tasks'],
                            # The legacy combined module grants both pages. New
                            # package modules grant only the menu named in the package.
                            'Financials & Sales': ['Sales', 'Financials & Sales', 'Expenses', 'Expense'],
                            'Sales': ['Sales', 'Financials & Sales'],
                            'Inventory': ['Inventory'],
                            'Outstanding': ['Outstanding', 'Expenses', 'Expense'],
                            'Expenses': ['Expenses', 'Expense'],
                            'Expense': ['Expenses', 'Expense'],
                            'Employee Management': ['Employee Management', 'Employee', 'Employees'],
                            'Employee': ['Employee Management', 'Employee', 'Employees'],
                            'Employees': ['Employee Management', 'Employee', 'Employees'],
                            'Users Management': ['Users Management'],
                            'Smart Farming Guide': ['Smart Farming Guide'],
                            'My Documents': ['My Documents'],
                            'Profile & Subscription': ['Profile & Subscription'],
                            'Reports': ['Reports']
                        }

                        allowed_menu_names = set()
                        for mod in allowed_modules:
                            allowed_menu_names.add(mod)
                            if mod in MODULE_MAPPING:
                                allowed_menu_names.update(MODULE_MAPPING[mod])

                        filtered_menu = []
                        for item in menu.get('menu', []):
                            if 'menu_header' in item:
                                filtered_menu.append(item)
                            else:
                                if item.get('name') in allowed_menu_names:
                                    filtered_menu.append(item)
                        menu['menu'] = filtered_menu

                # If logged-in user is a Staff/Manager, filter menu by staff permissions
                if staff_profile:
                    perms = staff_profile.permissions or []
                    # Standardize permission mapping aliases
                    ALIAS_MAP = {
                        'Dashboard': 'Dashboards',
                        'Dashboards': 'Dashboard',
                        'Finance': 'Sales',
                        'Financials & Sales': 'Sales',
                        'Sales': 'Financials & Sales',
                        'Assets': 'Inventory',
                        'Inventory': 'Assets',
                        'Guidelines': 'Smart Farming Guide',
                        'Smart Farming Guide': 'Guidelines',
                        'IOT Admin': 'Dashboards',
                        'Dashboards': 'IOT Admin',
                        'Documents': 'My Documents',
                        'My Documents': 'Documents',
                        'Employee': 'Employee Management',
                        'Employee Management': 'Employee',
                        'Task': 'Task Management',
                        'Tasks': 'Task',
                        'Task Management': 'Task',
                        'Expenses': 'Outstanding',
                        'Outstanding': 'Expenses',
                        'Reports': 'Reports',
                    }
                    expanded_perms = set(perms)
                    for p in perms:
                        if p in ALIAS_MAP:
                            expanded_perms.add(ALIAS_MAP[p])

                    if 'Financials & Sales' in expanded_perms or 'Finance' in expanded_perms or 'Sales' in expanded_perms:
                        expanded_perms.add('Sales')

                    if 'Expenses' in expanded_perms or 'Expense' in expanded_perms:
                        expanded_perms.add('Expenses')
                        expanded_perms.add('Outstanding')

                    if 'Employee Management' in expanded_perms or 'Employee' in expanded_perms:
                        expanded_perms.add('Employee')
                        expanded_perms.add('Employee Management')

                    show_all = ("ALL" in perms) or (staff_profile.is_role_manager and not perms)

                    if not show_all:
                        staff_filtered_menu = []
                        for item in menu.get('menu', []):
                            if 'menu_header' in item:
                                staff_filtered_menu.append(item)
                            else:
                                item_name = item.get('name')
                                if item_name in expanded_perms:
                                    staff_filtered_menu.append(item)
                        menu['menu'] = staff_filtered_menu
            except Exception as e:
                print(f"[MENU FILTER ERROR] {e}")
        else:
            if request.user.is_authenticated and hasattr(request.user, 'profile'):
                profile = request.user.profile
                from auth.portals import is_primary_admin
                primary_admin = is_primary_admin(request.user)
                if not primary_admin:
                    perms = profile.permissions or []
                    if "ALL" not in perms:
                        admin_filtered_menu = []
                        for item in menu.get('menu', []):
                            if 'menu_header' in item:
                                admin_filtered_menu.append(item)
                            else:
                                item_name = item.get('name')
                                if item_name in perms or item_name == 'Dashboards':
                                    admin_filtered_menu.append(item)
                        menu['menu'] = admin_filtered_menu

    except FileNotFoundError:
        print(f"[MENU] JSON not found: {json_path}")
        menu = {"menu": []}
    except json.JSONDecodeError as e:
        print(f"[MENU] JSON parse error in {json_path}: {e}")
        menu = {"menu": []}

    return {"menu_data": menu}

def notifications_data(request):
    """
    Fetches the unread notifications for the current authenticated user in their active workspace.
    Supports role scoping, farmer workspace, and manager farm scoping.
    """
    if not request.user.is_authenticated:
        return {'notifications': [], 'unread_notifications_count': 0}

    from apps.farmer.notification_utils import get_scoped_notifications

    qs = get_scoped_notifications(request.user, request=request)
    notifications = qs[:10]
    unread_count = qs.filter(is_read=False).count()

    return {
        'notifications': notifications,
        'unread_notifications_count': unread_count,
    }

def farmer_subscription_context(request):
    """
    Supplies active farmer subscription status, expiry warnings, and view-only state
    to all templates when a farmer or farm manager is logged in.
    """
    from auth.portals import is_admin_user
    if not request.user.is_authenticated or is_admin_user(request.user):
        return {'farmer_subscription_info': None}

    from apps.farmer.workspaces import resolve_workspace
    profile, staff = resolve_workspace(request)
    if not profile:
        user_prof = getattr(request.user, 'profile', None)
        if user_prof and getattr(user_prof, 'role', '') == 'farmer':
            profile = user_prof
        else:
            return {'farmer_subscription_info': None}

    from apps.superadmin.subscription_utils import get_farmer_subscription_details
    details = dict(get_farmer_subscription_details(profile) or {})
    details['is_manager_workspace'] = bool(staff)
    details['has_subscription_alert'] = bool(
        details.get('has_no_plan') or details.get('is_expired') or details.get('is_expiring_soon')
    )
    return {'farmer_subscription_info': details}


def workspace_context(request):
    """
    Supplies active workspace context and all available workspaces
    for dual-role users (Farmer & Farm Manager) to templates.
    """
    from auth.portals import is_admin_user
    if not request.user.is_authenticated or is_admin_user(request.user):
        return {
            'current_workspace': None,
            'user_workspaces': [],
            'has_multiple_workspaces': False,
            'can_register_own_farm': False,
        }

    from apps.farmer.views import get_user_workspaces

    workspaces = get_user_workspaces(request.user)
    active_role = request.session.get('active_role')
    active_target_id = request.session.get('active_staff_id') if active_role == 'manager' else request.session.get('active_farmer_id')

    current_ws = None
    for ws in workspaces:
        is_active = (ws['type'] == active_role and ws['target_id'] == active_target_id)
        ws['is_active'] = is_active
        if is_active:
            current_ws = ws


    can_register_own_farm = not any(w['type'] == 'farmer' for w in workspaces)

    from apps.farmer.workspaces import resolve_workspace
    active_farmer_prof, active_staff_obj = resolve_workspace(request)
    active_manager_name = active_staff_obj.name if active_staff_obj else (current_ws.get('manager_name') if current_ws else None)

    return {
        'current_workspace': current_ws,
        'user_workspaces': workspaces,
        'has_multiple_workspaces': len(workspaces) > 1,
        'can_register_own_farm': can_register_own_farm,
        'active_manager_name': active_manager_name,
        'active_manager_staff': active_staff_obj,
    }

