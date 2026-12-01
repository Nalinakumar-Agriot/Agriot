"""Notification queryset scoping utility for Multi-tenant workspaces (Farmer, Manager, Superadmin)."""
from django.db.models import Q
from auth.models import SystemNotification
from auth.portals import is_admin_user


def get_scoped_notifications(target, request=None):
    """
    Returns a scoped SystemNotification queryset tailored to the user and their active workspace:
    - Superadmin: sees all platform notifications (or broadcast to superadmin).
    - Manager in a Farmer's workspace: sees notifications for this workspace:
        * Excludes notifications referencing unmanaged farms or other managers' payroll/attendance.
        * Includes notifications for assigned/managed farms, crops on those farms, their own tasks/actions, and general workspace notifications.
    - Farmer: sees all notifications for their farm workspace.
    - Other users: sees their own personal notifications.
    """
    req = target if hasattr(target, 'user') else request
    user = req.user if req is not None and hasattr(req, 'user') else target

    if not user or not getattr(user, 'is_authenticated', False):
        return SystemNotification.objects.none()

    # Check superadmin
    if is_admin_user(user) or getattr(getattr(user, 'profile', None), 'role', '') == 'superadmin':
        return SystemNotification.objects.all().order_by('-created_at', '-id')

    # Resolve workspace if request is available
    active_mgr = None
    farmer_prof = None
    if req is not None:
        try:
            from apps.farmer.workspaces import resolve_workspace
            farmer_prof, active_mgr = resolve_workspace(req)
        except Exception:
            pass

    if not farmer_prof and hasattr(user, 'profile') and getattr(user.profile, 'role', '') == 'farmer':
        farmer_prof = user.profile

    # Case 1: Active workspace is a Manager acting on a Farmer's account
    if active_mgr and farmer_prof:
        from apps.farmer.models import Farm, FarmerStaff
        from apps.farmer.views import _manager_farm_q

        farmer_user = farmer_prof.user
        base_q = Q(user=farmer_user) | Q(user=user)
        if getattr(active_mgr, 'role', '') == 'Manager' or getattr(active_mgr, 'is_role_manager', False):
            base_q |= Q(user__isnull=True, role_target='manager')

        qs = SystemNotification.objects.filter(base_q)

        # Determine managed vs unmanaged farms
        all_farms = list(Farm.objects.filter(farmer=farmer_prof))
        managed_farms = list(Farm.objects.filter(farmer=farmer_prof).filter(_manager_farm_q(active_mgr)).distinct())
        unmanaged_farms = [f for f in all_farms if f not in managed_farms]
        unmanaged_farm_names = [f.land_name.strip() for f in unmanaged_farms if f.land_name and f.land_name.strip()]

        for ufn in unmanaged_farm_names:
            qs = qs.exclude(Q(title__icontains=ufn) | Q(message__icontains=ufn))

        # Exclude notifications mentioning other managers by name unless action was by active_mgr
        mgr_name = active_mgr.name.strip() if active_mgr.name else ''
        other_mgrs = FarmerStaff.objects.filter(farmer=farmer_prof).filter(
            Q(is_role_manager=True) | Q(role__iexact='manager')
        ).exclude(id=active_mgr.id)

        for om in other_mgrs:
            om_name = om.name.strip() if om.name else ''
            if om_name:
                om_filter = Q(title__icontains=om_name) | Q(message__icontains=om_name)
                if mgr_name:
                    om_filter &= ~Q(message__icontains=f"Action by: {mgr_name}")
                qs = qs.exclude(om_filter)

        return qs.order_by('-created_at', '-id')

    # Case 2: Farmer acting in their own workspace
    if farmer_prof and not active_mgr:
        base_q = Q(user=user)
        if farmer_prof.user and farmer_prof.user != user:
            base_q |= Q(user=farmer_prof.user)
        base_q |= Q(user__isnull=True, role_target='farmer')
        return SystemNotification.objects.filter(base_q).order_by('-created_at', '-id')

    # Case 3: Standard user / default
    role = getattr(getattr(user, 'profile', None), 'role', None)
    base_q = Q(user=user)
    if role:
        base_q |= Q(user__isnull=True, role_target=role)
    return SystemNotification.objects.filter(base_q).order_by('-created_at', '-id')
