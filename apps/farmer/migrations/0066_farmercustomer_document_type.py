from django.db import migrations, models


def copy_existing_document_types(apps, schema_editor):
    FarmerCustomer = apps.get_model('farmer', 'FarmerCustomer')
    for customer in FarmerCustomer.objects.select_related('document').filter(document__isnull=False):
        customer.document_type = customer.document.category
        customer.save(update_fields=['document_type'])


class Migration(migrations.Migration):

    dependencies = [
        ('farmer', '0065_alter_farmerstaff_user'),
    ]

    operations = [
        migrations.AddField(
            model_name='farmercustomer',
            name='document_type',
            field=models.CharField(blank=True, max_length=255, null=True),
        ),
        migrations.RunPython(copy_existing_document_types, migrations.RunPython.noop),
    ]
