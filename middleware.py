from django.shortcuts import redirect
from auth.portals import admin_can_access, is_admin_user, is_primary_admin

class RoleRedirectMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def process_view(self, request, view_func, view_args, view_kwargs):
        if not request.user.is_authenticated:
            return None
        if view_func.__module__ == 'apps.superadmin.views':
            exempt = {'login_view', 'logout_view', 'update_my_profile', 'forgot_password', 'verify_otp', 'reset_password', 'ajax_quick_list_master_items'}
            if view_func.__name__ in exempt:
                return None
            permission = self._admin_permission_for_path(request.path)
            if permission == '__primary__' and not is_primary_admin(request.user):
                return self._admin_denied(request)
            if permission and permission != '__primary__' and not admin_can_access(request.user, permission):
                return self._admin_denied(request)
            return None
        if not (view_func.__module__ == 'apps.farmer.views' or view_func.__module__.startswith('apps.farmer.')):
            return None
        if is_admin_user(request.user):
            return redirect('superadmin-dashboard')
        if view_func.__name__ in {
            'login_view', 'otp_verify', 'resend_login_otp', 'farmer_logout',
            'select_workspace_view', 'switch_workspace_view', 'farmer_register',
            'share_document_view',
        } or view_func.__name__.startswith('register_'):
            return None
        from apps.farmer.workspaces import resolve_workspace
        profile, staff = resolve_workspace(request)
        if profile is None:
            for key in ('active_role', 'active_farmer_id', 'active_staff_id'):
                request.session.pop(key, None)
            return redirect('select-workspace')
        if not request.session.get('active_role'):
            request.session['active_role'] = 'manager' if staff else 'farmer'
            request.session['active_farmer_id'] = profile.pk
            request.session['active_staff_id'] = staff.pk if staff else None
        module = self._module_for_path(request.path)
        if module:
            from apps.farmer.access import can_access_module, denied_module_response
            allowed_modules = module if isinstance(module, (tuple, list, set)) else (module,)
            if not any(can_access_module(request, mod) for mod in allowed_modules):
                return denied_module_response(request, allowed_modules[0])
        return None

    @staticmethod
    def _module_for_path(path):
        if not path:
            return None
        path = path.lower().strip()
        if path.startswith('/farmer/'):
            path = path[len('/farmer'):]
        elif path == '/farmer':
            path = '/'
        if not path.startswith('/'):
            path = '/' + path
        clean_path = path if path.endswith('/') else (path + '/')

        if clean_path.startswith('/documents/share/'):
            return None

        path_modules = (
            ('/dashboard/', 'Dashboard'),
            ('/employee/', 'Employee'),
            ('/users/add/', ('Employee', 'Users Management')),
            ('/users/update/', ('Employee', 'Users Management')),
            ('/users/delete/', ('Employee', 'Users Management')),
            ('/users/check_mobile/', ('Employee', 'Users Management')),
            ('/users/quick_add_designation/', ('Employee', 'Users Management')),
            ('/users/quick_add_document_type/', ('Employee', 'Users Management')),
            ('/users/', 'Users Management'),
            ('/farms/', 'Farms'),
            ('/manage_task/', 'Task'),
            ('/tasks/', 'Task'),
            ('/manage_market/', 'Market & Resources Hub'),
            ('/financials_sales/', 'Sales'),
            ('/sales/', 'Sales'),
            ('/customer/', 'Sales'),
            ('/vendor/', 'Sales'),
            ('/upcoming_payments/', 'Sales'),
            ('/expenses/', 'Expenses'),
            ('/inventory/', 'Inventory'),
            ('/consumption/', 'Inventory'),
            ('/outstanding/', 'Expenses'),
            ('/reports/', 'Reports'),
            ('/guidelines/', 'Smart Farming Guide'),
            ('/documents/', 'My Documents'),
        )
        return next((module for prefix, module in path_modules if clean_path.startswith(prefix)), None)

    @staticmethod
    def _admin_permission_for_path(path):
        path = path.lower().replace('/admin-panel/', '/admin/')
        path_permissions = (
            ('/admin/dashboard/', 'Dashboards'), ('/admin/farmers/', 'Farmers Management'),
            ('/admin/activation-requests', 'Farmers Management'),
            ('/admin/market', 'Market Management'), ('/admin/schedule', 'Schedule Management'),
            ('/admin/nearby', 'Near By Locations'), ('/admin/workers', 'Workers Availability'),
            ('/admin/rentals', 'Rental Availability'), ('/admin/guidelines', 'Guidelines Management'),
            ('/admin/documents', 'Documents'), ('/admin/users', 'Users Management'),
            ('/admin/reports', 'Reports'), ('/admin/general_settings', 'Settings'),
            ('/admin/integrations', 'Settings'), ('/admin/state_settings', 'Settings'),
            ('/admin/city_settings', 'Settings'), ('/admin/taluk_settings', 'Settings'),
            ('/admin/ajax/', 'Settings'), ('/admin/product_', 'Settings'),
            ('/admin/soil_', 'Settings'), ('/admin/crop_', 'Settings'),
            ('/admin/sales_deduction', 'Settings'), ('/admin/schedule_activity', 'Settings'),
            ('/admin/location_category', 'Settings'), ('/admin/man_power', 'Settings'),
            ('/admin/guideline_category', 'Settings'), ('/admin/document_', 'Settings'),
            ('/admin/inventory_', 'Settings'), ('/admin/storage_', 'Settings'),
            ('/admin/harvesting_', 'Settings'), ('/admin/hardware_', 'Settings'),
            ('/admin/expense_', 'Settings'), ('/admin/designation', 'Settings'),
            ('/admin/customer_type', 'Settings'), ('/admin/task_', 'Settings'),
            ('/admin/irrigation_', 'Settings'), ('/admin/water_', 'Settings'),
            ('/admin/electricity_', 'Settings'), ('/admin/farming_', 'Settings'),
            ('/admin/fencing_', 'Settings'), ('/admin/maintenance_', 'Settings'),
            ('/admin/health_', 'Settings'),
            ('/admin/packages', '__primary__'), ('/admin/subscriptions', '__primary__'),
        )
        return next((permission for prefix, permission in path_permissions if path.startswith(prefix)), '__primary__')

    @staticmethod
    def _admin_denied(request):
        from django.contrib import messages
        messages.error(request, 'You do not have permission to access this administration module.')
        return redirect('superadmin-dashboard')

    def __call__(self, request):
        path = request.path

        # Redirect accidental "framer" spelling to "farmer"
        if 'framer' in path:
            new_path = path.replace('framer', 'farmer')
            return redirect(new_path)

        # If user is authenticated
        if request.user.is_authenticated:
            request.user._current_request = request

            # Farmer deactivation revokes the owner session, not other manager roles.
            from apps.farmer.workspaces import farmer_is_inactive
            profile = getattr(request.user, 'profile', None)
            if (not is_admin_user(request.user) and profile
                    and profile.role == 'farmer' and farmer_is_inactive(profile)
                    and request.session.get('active_role') == 'farmer'):
                from django.contrib.auth import logout
                logout(request)
                request.session['inactive_farmer_message'] = (
                    'Your farmer account is inactive. Please contact your administrator.'
                )
                return redirect('farmer-login')

            is_farmer_portal_user = False
            if is_admin_user(request.user):
                is_farmer_portal_user = False
            elif request.user.staff_assignments.exists():
                is_farmer_portal_user = True
            elif hasattr(request.user, 'profile') and request.user.profile.role in ['farmer', 'staff']:
                is_farmer_portal_user = True

            # If selecting workspace or switching workspace, permit directly
            if 'select-workspace' in path or 'switch-workspace' in path:
                return self.get_response(request)

            # Prevent going back to login pages
            if path in ['/', '/login/', '/farmer', '/farmer/', '/admin', '/admin/', '/admin-panel', '/admin-panel/']:
                if is_farmer_portal_user:
                    if not request.session.get('active_role'):
                        from django.contrib.auth import logout
                        logout(request)
                        request.session.flush()
                        return redirect('farmer-login')
                    return redirect('/farmer/dashboard/')
                else:
                    return redirect('/admin/dashboard/')
            
            # Restrict cross-panel access
            if is_farmer_portal_user:
                if path in ['/admin/logout/', '/admin-panel/logout/']:
                    from django.contrib.auth import logout
                    logout(request)
                    return redirect('farmer-login')

                if path.startswith('/admin/') or path.startswith('/admin-panel/') or path in ['/admin', '/admin-panel']:
                    return redirect('/farmer/dashboard/')

                # Enforce View-Only mode if farmer subscription is expired
                if request.method in ['POST', 'PUT', 'DELETE', 'PATCH']:
                    exempt_paths = [
                        '/farmer/logout/',
                        '/logout/',
                        '/farmer/switch_plan/',
                        '/switch_plan/',
                        '/farmer/verify_payment/',
                        '/verify_payment/',
                        '/farmer/verify_otp_and_payment/',
                        '/verify_otp_and_payment/',
                        '/farmer/send_otp/',
                        '/send_otp/',
                        '/farmer/register/',
                        '/register/',
                        '/api/notifications/mark-read/',
                        '/api/notifications/clear/'
                    ]
                    if not any(path.startswith(ep) for ep in exempt_paths):
                        from apps.farmer.views import get_farmer_profile
                        profile = get_farmer_profile(request)
                        if not profile:
                            profile = getattr(request.user, 'profile', None)
                        if profile:
                            from apps.superadmin.subscription_utils import get_farmer_subscription_details
                            sub_info = get_farmer_subscription_details(profile)
                            if not sub_info['can_mutate']:
                                from django.http import JsonResponse
                                from django.contrib import messages
                                if sub_info.get('has_no_plan'):
                                    msg = "You do not have an active subscription plan yet. Please purchase a plan to start adding or editing records."
                                else:
                                    msg = "Your subscription plan has expired! You are in View-Only Mode. Please renew your plan to make changes."

                                if request.headers.get('x-requested-with') == 'XMLHttpRequest' or (request.content_type and 'application/json' in request.content_type):
                                    return JsonResponse({
                                        'status': 'error',
                                        'expired': not sub_info.get('has_no_plan'),
                                        'has_no_plan': sub_info.get('has_no_plan', False),
                                        'message': msg,
                                        'redirect_url': '/farmer/profile_view/#subscription'
                                    }, status=403)
                                messages.error(request, msg)
                                return redirect('/farmer/profile_view/#subscription')
            else:
                if path in ['/farmer/logout/', '/logout/']:
                    from django.contrib.auth import logout
                    logout(request)
                    return redirect('home')

                if path.startswith('/farmer/') or path in ['/farmer', '/']:
                    return redirect('/admin/dashboard/')
        else:
            # User is NOT authenticated
            # Allow access to login, forgot password, etc.
            allowed_paths = [
                '/', 
                '/login/', 
                '/admin',
                '/admin/',
                '/admin-panel',
                '/admin-panel/', 
                '/admin/forgot-password/', 
                '/admin-panel/forgot-password/', 
                '/admin/verify-otp/', 
                '/admin-panel/verify-otp/', 
                '/admin/reset-password/',
                '/admin-panel/reset-password/',
                '/farmer/landing_page/',
                '/landing_page/',
                '/farmer',
                '/farmer/',
                '/farmer/register/',
                '/register/',
                '/farmer/otp-verify/',
                '/otp-verify/',
                '/farmer/resend-otp/',
                '/resend-otp/',
                '/farmer/send_otp/',
                '/send_otp/',
                '/farmer/verify_otp_and_payment/',
                '/verify_otp_and_payment/',
                '/farmer/verify_payment/',
                '/verify_payment/'
            ]
            from django.conf import settings
            public_prefixes = ['/static/', '/media/', '/api/', '/farmer/register/', '/register/', '/farmer/farms/get_']
            if getattr(settings, 'DEBUG', False):
                public_prefixes.extend(['/swagger/', '/redoc/', '/swagger.json'])

            if not any(path == p for p in allowed_paths) and not path.startswith(tuple(public_prefixes)):
                if path.startswith('/admin/') or path.startswith('/admin-panel/') or path in ['/admin', '/admin-panel']:
                    return redirect('/admin/')
                return redirect('/')


        response = self.get_response(request)

        # Prevent browser caching for all page responses (exclude static files)
        if not path.startswith('/static/'):
            response['Cache-Control'] = 'no-cache, no-store, must-revalidate'
            response['Pragma'] = 'no-cache'
            response['Expires'] = '0'

        return response
