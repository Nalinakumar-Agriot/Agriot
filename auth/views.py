from django.http import JsonResponse
from django.contrib.auth.decorators import login_required
from apps.farmer.notification_utils import get_scoped_notifications

@login_required
def mark_all_notifications_read(request):
    qs = get_scoped_notifications(request.user, request=request)
    qs.filter(is_read=False).update(is_read=True)
    return JsonResponse({'status': 'success'})

@login_required
def clear_all_notifications(request):
    from apps.farmer.workspaces import resolve_workspace
    farmer_prof, active_mgr = resolve_workspace(request)
    qs = get_scoped_notifications(request.user, request=request)
    if active_mgr:
        qs.update(is_read=True)
    else:
        qs.delete()
    return JsonResponse({'status': 'success'})
