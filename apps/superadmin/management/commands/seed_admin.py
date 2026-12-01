from django.core.management.base import BaseCommand
from django.contrib.auth.models import User
from auth.models import Profile

class Command(BaseCommand):
    help = 'Seeds one superadmin user with mobile number and password'

    def handle(self, *args, **kwargs):
        mobile_number = "7548834011"
        password = "admin@123"
        username = "7548834011"

        user = (
            User.objects.filter(is_superuser=True).first()
            or User.objects.filter(username=username).first()
            or User.objects.filter(username="admin").first()
            or User.objects.filter(profile__mobile_number=mobile_number).first()
        )

        if user:
            user.username = username
            user.email = "admin@agriot.com"
            user.set_password(password)
            user.is_superuser = True
            user.is_staff = True
            user.is_active = True
            user.save()
            self.stdout.write(getattr(self.style, 'SUCCESS')(f'Successfully updated superadmin user: {user.username} with new credentials.'))
        else:
            user = User.objects.create_superuser(
                username=username,
                email="admin@agriot.com",
                password=password
            )
            self.stdout.write(getattr(self.style, 'SUCCESS')(f'Successfully created superadmin user: {username}'))

        # Update or create profile with mobile number and superadmin role
        profile, created = Profile.objects.get_or_create(user=user)
        profile.mobile_number = mobile_number
        profile.role = 'superadmin'
        profile.status = 'Active'
        profile.save()

        if created:
            self.stdout.write(getattr(self.style, 'SUCCESS')(f'Created profile for superadmin with mobile number {mobile_number}.'))
        else:
            self.stdout.write(getattr(self.style, 'SUCCESS')(f'Updated profile for superadmin with mobile number {mobile_number}.'))

        self.stdout.write(getattr(self.style, 'SUCCESS')(f'SuperAdmin Credentials: Login={mobile_number} | Password={password}'))
