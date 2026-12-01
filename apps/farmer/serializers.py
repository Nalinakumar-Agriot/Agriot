from decimal import Decimal

from rest_framework import serializers

from apps.farmer.acreage import (
    active_crop_splits_for_farmer,
    active_farms_for_farmer,
    allocated_crop_acres,
    parse_acres,
    parse_package_acre_limit,
    total_farmer_farm_acres,
)


class FarmerRegistrationSerializer(serializers.Serializer):
    name = serializers.CharField(max_length=150)
    mobile = serializers.RegexField(r'^[6-9]\d{9}$', max_length=10)
    email = serializers.EmailField(required=False, allow_blank=True, max_length=100)
    gender = serializers.ChoiceField(
        choices=('Male', 'Female', 'Other'),
        error_messages={'required': 'Gender is required.'},
    )
    farmer_type = serializers.ChoiceField(
        choices=('individual', 'company'),
        error_messages={'required': 'Farmer category is required.'},
    )
    company_name = serializers.CharField(
        max_length=255, required=False, allow_blank=True
    )
    state_id = serializers.IntegerField(
        error_messages={'required': 'State is required.'}
    )
    district_id = serializers.IntegerField(
        error_messages={'required': 'District is required.'}
    )
    taluk = serializers.CharField(max_length=100, required=False, allow_blank=True)
    village = serializers.CharField(max_length=100, required=False, allow_blank=True)
    pincode = serializers.CharField(max_length=6, required=False, allow_blank=True)
    address = serializers.CharField(required=False, allow_blank=True)

    def validate_name(self, value):
        value = value.strip()
        if not value:
            raise serializers.ValidationError('Name is required.')
        return value

    def validate_email(self, value):
        return value.strip().lower()

    def validate_pincode(self, value):
        value = (value or '').strip()
        if value and (not value.isdigit() or len(value) > 6):
            raise serializers.ValidationError(
                'Pincode must be up to 6 digits.'
            )
        return value

    def validate(self, attrs):
        from apps.superadmin.models import City, State

        farmer_type = attrs.get('farmer_type') or 'individual'
        company_name = (attrs.get('company_name') or '').strip()
        if farmer_type == 'company' and not company_name:
            raise serializers.ValidationError({
                'company_name': 'Company name is required for company registration.'
            })
        attrs['company_name'] = company_name if farmer_type == 'company' else ''
        attrs['taluk'] = (attrs.get('taluk') or '').strip()
        attrs['village'] = (attrs.get('village') or '').strip()
        attrs['address'] = (attrs.get('address') or '').strip()

        if not State.objects.filter(pk=attrs['state_id']).exists():
            raise serializers.ValidationError({
                'state_id': 'Selected state is not valid.'
            })
        if not City.objects.filter(pk=attrs['district_id']).exists():
            raise serializers.ValidationError({
                'district_id': 'Selected district is not valid.'
            })
        return attrs

class FarmerRegistrationVerifyOTPSerializer(serializers.Serializer):
    mobile = serializers.RegexField(r'^[6-9]\d{9}$', max_length=10)
    otp = serializers.RegexField(r'^\d{6}$', max_length=6)


class FarmerSendOTPSerializer(serializers.Serializer):
    mobile = serializers.CharField(max_length=10, min_length=10, help_text="10-digit mobile number")

    def validate_mobile(self, value):
        if not value.isdigit():
            raise serializers.ValidationError("Mobile number must contain only digits.")
        return value

class FarmerVerifyOTPSerializer(serializers.Serializer):
    mobile = serializers.CharField(max_length=10, min_length=10, help_text="10-digit mobile number")
    otp = serializers.CharField(max_length=6, min_length=6, help_text="6-digit OTP received via SMS")

    def validate_mobile(self, value):
        if not value.isdigit():
            raise serializers.ValidationError("Mobile number must contain only digits.")
        return value

class FarmerProfileDetailSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    mobile_number = serializers.CharField()
    email = serializers.EmailField(allow_null=True)
    status = serializers.CharField()
    state_name = serializers.CharField(source='state.name', allow_null=True)
    district_name = serializers.CharField(source='district.name', allow_null=True)
    pincode = serializers.CharField(allow_null=True)
    land_count = serializers.SerializerMethodField()
    crop_count = serializers.SerializerMethodField()
    
    profile = serializers.SerializerMethodField()
    name = serializers.SerializerMethodField()
    farmer_id = serializers.SerializerMethodField()
    main_harvest_crop = serializers.SerializerMethodField()
    active_acreage = serializers.SerializerMethodField()
    soil_health_index = serializers.SerializerMethodField()
    date_registered = serializers.SerializerMethodField()

    # Personal KYC details (shared with website farmer_profile page)
    farmer_type = serializers.CharField(allow_null=True, required=False)
    company_name = serializers.CharField(allow_null=True, required=False)
    company_mobile_number = serializers.CharField(allow_null=True, required=False)
    msme_number = serializers.CharField(allow_null=True, required=False)
    msme_certificate = serializers.FileField(allow_null=True, required=False)
    aadhaar_number = serializers.CharField(allow_null=True, required=False)
    pan_number = serializers.CharField(allow_null=True, required=False)
    pmkisan_id = serializers.CharField(allow_null=True, required=False)
    father_name = serializers.CharField(allow_null=True, required=False)
    guardian_name = serializers.CharField(allow_null=True, required=False)
    gender = serializers.CharField(allow_null=True, required=False)
    date_of_birth = serializers.DateField(allow_null=True, required=False)
    educational_qualification = serializers.CharField(allow_null=True, required=False)
    taluka = serializers.CharField(allow_null=True, required=False)
    village = serializers.CharField(allow_null=True, required=False)
    address = serializers.CharField(allow_null=True, required=False)
    
    def get_profile(self, obj):
        if obj.profile_image:
            return obj.profile_image.url
        return ""
        
    def get_name(self, obj):
        return obj.user.first_name if obj.user.first_name else obj.user.username
        
    def get_farmer_id(self, obj):
        return obj.user.username
        
    def get_main_harvest_crop(self, obj):
        from apps.farmer.models import CropSplit
        split = CropSplit.objects.filter(farm__farmer=obj).exclude(stage__in=['Harvested', 'Sold']).first()
        if split and split.crop:
            return split.crop.name
        return "N/A"
        
    def get_active_acreage(self, obj):
        from apps.farmer.models import Farm
        farms = Farm.objects.filter(farmer=obj)
        total = sum([float(f.total_area) for f in farms if f.total_area and f.total_area.replace('.','',1).isdigit()])
        return f"{total} Acres"
        
    def get_soil_health_index(self, obj):
        from apps.farmer.models import Farm
        farm = Farm.objects.filter(farmer=obj).first()
        if farm and farm.health_indicator:
            return f"{farm.health_indicator}/100 index"
        return "N/A"
        
    def get_date_registered(self, obj):
        return obj.user.date_joined.strftime("%d-%b-%Y")
    
    def get_land_count(self, obj):
        from apps.farmer.models import Farm
        return Farm.objects.filter(farmer=obj).count()
        
    def get_crop_count(self, obj):
        from apps.farmer.models import CropSplit
        return CropSplit.objects.filter(farm__farmer=obj).exclude(stage__in=['Harvested', 'Sold']).count()
        
    def update(self, instance, validated_data):
        instance.email = validated_data.get('email', instance.email)
        instance.pincode = validated_data.get('pincode', instance.pincode)
        instance.save()
        return instance


class ManagerProfileDetailSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    name = serializers.CharField()
    mobile_number = serializers.CharField()
    email = serializers.EmailField(allow_blank=True, allow_null=True)
    role = serializers.CharField()
    designation = serializers.SerializerMethodField()
    status = serializers.CharField()
    gender = serializers.CharField(allow_blank=True, allow_null=True)
    date_of_birth = serializers.DateField(allow_null=True)
    date_of_joining = serializers.DateField(allow_null=True)
    address = serializers.CharField(allow_blank=True, allow_null=True)
    profile = serializers.SerializerMethodField()
    date_registered = serializers.SerializerMethodField()
    is_manager = serializers.BooleanField(source='is_role_manager')

    def get_designation(self, obj):
        return obj.designation.name if obj.designation else obj.role

    def get_profile(self, obj):
        return obj.profile_image.url if obj.profile_image else ''

    def get_date_registered(self, obj):
        return obj.created_at.strftime('%d-%b-%Y') if obj.created_at else ''

class FarmerSubscriptionSerializer(serializers.Serializer):
    id = serializers.IntegerField(read_only=True)
    farmer = serializers.IntegerField(source='farmer.id', read_only=True)
    package = serializers.IntegerField(source='package.id', read_only=True, allow_null=True)
    billing_cycle = serializers.CharField()
    billing_cycle_label = serializers.SerializerMethodField()
    auto_renew = serializers.BooleanField()
    amount_paid = serializers.DecimalField(max_digits=10, decimal_places=2, allow_null=True)
    credit_applied = serializers.DecimalField(max_digits=10, decimal_places=2, allow_null=True)
    scheduled_package = serializers.IntegerField(
        source='scheduled_package.id',
        read_only=True,
        allow_null=True,
    )
    scheduled_package_name = serializers.SerializerMethodField()
    scheduled_billing_cycle = serializers.CharField(allow_null=True)
    created_at = serializers.DateTimeField(read_only=True)
    updated_at = serializers.DateTimeField(read_only=True)
    package_name = serializers.CharField(source='package.name', allow_null=True)
    modules = serializers.JSONField(source='package.modules', allow_null=True)
    package_price = serializers.DecimalField(source='package.price', max_digits=10, decimal_places=2, allow_null=True)
    monthly_amount = serializers.DecimalField(max_digits=10, decimal_places=2)
    payment_status = serializers.CharField()
    subscription_status = serializers.CharField()
    start_date = serializers.DateField()
    end_date = serializers.DateField()
    
    max_acre_limit = serializers.CharField(source='package.max_acre_support', allow_null=True)
    balance_acre_limit = serializers.SerializerMethodField()
    max_land_limit = serializers.CharField(source='package.my_land', allow_null=True)
    balance_land_limit = serializers.SerializerMethodField()
    max_crop_limit = serializers.CharField(source='package.my_crop', allow_null=True)
    balance_crop_limit = serializers.SerializerMethodField()
    max_user_limit = serializers.CharField(source='package.my_users', allow_null=True)
    balance_user_limit = serializers.SerializerMethodField()

    def get_billing_cycle_label(self, obj):
        from apps.superadmin.subscription_utils import billing_cycle_label
        return billing_cycle_label(obj.billing_cycle)

    def get_scheduled_package_name(self, obj):
        return obj.scheduled_package.name if obj.scheduled_package else None

    def get_balance_acre_limit(self, obj):
        limit = obj.package.max_acre_support if obj.package else None
        if not limit:
            return None
        try:
            limit_val = float(limit)
        except ValueError:
            return limit
            
        try:
            total_used = float(total_farmer_farm_acres(obj.farmer))
        except ValueError as exc:
            raise serializers.ValidationError(
                {'balance_acre_limit': str(exc)}
            ) from exc
        balance = limit_val - total_used
        return str(round(balance, 2)) if balance > 0 else "0"

    def get_balance_land_limit(self, obj):
        limit = obj.package.my_land if obj.package else None
        if not limit:
            return None
        try:
            limit_val = int(limit)
        except ValueError:
            return limit
            
        used = active_farms_for_farmer(obj.farmer).count()
        balance = limit_val - used
        return str(balance) if balance > 0 else "0"

    def get_balance_crop_limit(self, obj):
        limit = obj.package.my_crop if obj.package else None
        if not limit:
            return None
        try:
            limit_val = int(limit)
        except ValueError:
            return limit
            
        used = active_crop_splits_for_farmer(obj.farmer).count()
        balance = limit_val - used
        return str(balance) if balance > 0 else "0"

    def get_balance_user_limit(self, obj):
        limit = obj.package.my_users if obj.package else None
        if not limit:
            return None
        try:
            limit_val = int(limit)
        except ValueError:
            return limit
            
        from apps.farmer.models import FarmerStaff
        used = FarmerStaff.objects.filter(farmer=obj.farmer).count()
        balance = limit_val - used
        return str(balance) if balance > 0 else "0"

from apps.farmer.models import Farm


class FarmSerializer(serializers.ModelSerializer):
    crop_type_name = serializers.CharField(source='crop_type.name', read_only=True, allow_null=True)
    state_name = serializers.CharField(source='state.name', read_only=True, allow_null=True)
    district_name = serializers.CharField(source='district.name', read_only=True, allow_null=True)
    taluk_name = serializers.CharField(source='taluk.name', read_only=True, allow_null=True)
    crop_count = serializers.SerializerMethodField()
    allocated_acres = serializers.SerializerMethodField()
    can_delete = serializers.SerializerMethodField()
    delete_block_reason = serializers.SerializerMethodField()
    is_inactive = serializers.SerializerMethodField()
    is_empty = serializers.SerializerMethodField()
    can_farmer_reactivate = serializers.SerializerMethodField()
    farm_action_reasons = serializers.SerializerMethodField()

    class Meta:
        model = Farm
        fields = '__all__'
        read_only_fields = ['farmer', 'created_at', 'updated_at']

    def validate_total_area(self, value):
        acres = parse_acres(value)
        if acres is None or acres <= 0:
            raise serializers.ValidationError(
                'Farm area must be a valid number greater than zero.'
            )
        return value

    def validate(self, attrs):
        total_area = attrs.get('total_area')
        if total_area is None:
            return attrs

        acres = parse_acres(total_area)
        profile = self.context.get('farmer_profile')
        if profile is None and self.instance is not None:
            profile = self.instance.farmer
        if profile is None:
            raise serializers.ValidationError({
                'total_area': 'A farmer profile is required to validate acreage.'
            })

        if self.instance is not None:
            try:
                allocated = allocated_crop_acres(self.instance)
            except ValueError as exc:
                raise serializers.ValidationError({'total_area': str(exc)}) from exc
            if allocated > acres:
                raise serializers.ValidationError({
                    'total_area': (
                        'Farm area cannot be smaller than the acreage allocated '
                        'to non-inactive crops.'
                    )
                })

        from apps.superadmin.models import Subscription

        subscription = (
            Subscription.objects.filter(
                farmer=profile,
                subscription_status='active',
            )
            .select_related('package')
            .order_by('-created_at', '-id')
            .first()
        )
        if subscription is None or subscription.package is None:
            raise serializers.ValidationError({
                'total_area': 'An active subscription is required to validate farm acreage.'
            })

        try:
            max_acres = parse_package_acre_limit(
                subscription.package.max_acre_support
            )
            farm_is_active = True
            if self.instance is not None:
                health_indicator = str(
                    attrs.get('health_indicator', self.instance.health_indicator) or ''
                ).strip().lower()
                notes = str(attrs.get('notes', self.instance.notes) or '').upper()
                farm_is_active = (
                    health_indicator != 'inactive'
                    and '[INACTIVE]' not in notes
                    and '[DOWNGRADE_INACTIVE]' not in notes
                )
            if max_acres is not None and farm_is_active:
                used_by_other_farms = total_farmer_farm_acres(
                    profile,
                    exclude_farm_id=(
                        self.instance.pk if self.instance is not None else None
                    ),
                )
                if used_by_other_farms + acres > max_acres:
                    raise serializers.ValidationError({
                        'total_area': (
                            'Farm acreage exceeds the subscription limit '
                            f'of {max_acres} acres.'
                        )
                    })
        except ValueError as exc:
            raise serializers.ValidationError({'total_area': str(exc)}) from exc
        return attrs

    def get_crop_count(self, obj):
        # Summarize from prefetched splits to avoid a query per farm.
        return sum(
            1 for s in obj.splits.all()
            if str(s.stage or '').strip().lower() not in {
                'inactive',
                'harvested',
                'sold',
            }
        )

    def get_allocated_acres(self, obj):
        try:
            return round(float(allocated_crop_acres(obj)), 4)
        except ValueError as exc:
            raise serializers.ValidationError(
                {'allocated_acres': str(exc)}
            ) from exc

    def _get_delete_block_reason(self, obj):
        if not hasattr(self, "_farm_delete_block_reasons"):
            self._farm_delete_block_reasons = {}
        if obj.pk not in self._farm_delete_block_reasons:
            from apps.farmer.deletion_rules import farm_delete_block_reason

            self._farm_delete_block_reasons[obj.pk] = farm_delete_block_reason(obj)
        return self._farm_delete_block_reasons[obj.pk]

    def get_can_delete(self, obj):
        return self._get_delete_block_reason(obj) is None

    def get_delete_block_reason(self, obj):
        return self._get_delete_block_reason(obj)

    def get_is_inactive(self, obj):
        from apps.farmer.views import _get_farm_action_state
        return _get_farm_action_state(obj, obj.farmer)['is_inactive']

    def get_is_empty(self, obj):
        from apps.farmer.views import _get_farm_action_state
        return _get_farm_action_state(obj, obj.farmer)['is_empty']

    def get_can_farmer_reactivate(self, obj):
        from apps.farmer.views import _get_farm_action_state
        return _get_farm_action_state(obj, obj.farmer)['can_farmer_reactivate']

    def get_farm_action_reasons(self, obj):
        from apps.farmer.views import _get_farm_action_state
        return _get_farm_action_state(obj, obj.farmer)['action_reasons']

from apps.farmer.models import CropSplit, FarmActivity, FarmTask


class RoundedDecimalField(serializers.DecimalField):
    """DecimalField that rounds input to decimal_places before validating,
    so high-precision doubles (e.g. GPS coordinates from map pickers)
    don't fail with digit-limit errors."""

    def to_internal_value(self, data):
        try:
            from decimal import Decimal, InvalidOperation, ROUND_HALF_UP
            quant = Decimal(1).scaleb(-self.decimal_places)
            data = Decimal(str(data)).quantize(quant, rounding=ROUND_HALF_UP)
        except (InvalidOperation, ValueError, TypeError):
            pass
        return super().to_internal_value(data)


class CropSplitSerializer(serializers.ModelSerializer):
    crop_name = serializers.CharField(source='crop.name', read_only=True, allow_null=True)
    supervisor_ids = serializers.SerializerMethodField()
    supervisor_names = serializers.SerializerMethodField()
    market_price = serializers.SerializerMethodField()
    can_delete = serializers.SerializerMethodField()
    delete_block_reason = serializers.SerializerMethodField()
    has_actions = serializers.SerializerMethodField()
    action_reasons = serializers.SerializerMethodField()
    is_permanently_inactive = serializers.SerializerMethodField()
    can_reactivate = serializers.SerializerMethodField()
    crop_latitude = RoundedDecimalField(
        max_digits=18, decimal_places=8, allow_null=True, required=False)
    crop_longitude = RoundedDecimalField(
        max_digits=18, decimal_places=8, allow_null=True, required=False)

    class Meta:
        model = CropSplit
        fields = '__all__'

    def validate_acreage(self, value):
        if not value.is_finite() or value <= 0:
            raise serializers.ValidationError(
                'Crop acreage must be a valid number greater than zero.'
            )
        return value

    def validate(self, attrs):
        if (
            self.instance is not None
            and self.instance.stage == 'Inactive'
            and str(attrs.get('stage', 'Inactive')).strip().lower() != 'inactive'
        ):
            raise serializers.ValidationError({
                'stage': 'This crop is permanently inactive and cannot be reactivated.'
            })

        if 'acreage' not in attrs:
            return attrs

        farm = attrs.get('farm') or getattr(self.instance, 'farm', None)
        if farm is None:
            return attrs

        farm_area = parse_acres(farm.total_area)
        if farm_area is None or farm_area <= 0:
            raise serializers.ValidationError({
                'acreage': 'The farm must have a valid area before adding crops.'
            })

        acreage = attrs['acreage']
        if acreage > farm_area:
            raise serializers.ValidationError({
                'acreage': 'Crop acreage cannot exceed the farm total area.'
            })

        proposed_stage = attrs.get(
            'stage',
            getattr(self.instance, 'stage', 'Sown'),
        )
        if str(proposed_stage or '').strip().lower() != 'inactive':
            try:
                allocated = allocated_crop_acres(
                    farm,
                    exclude_split_id=(
                        self.instance.pk if self.instance is not None else None
                    ),
                )
            except ValueError as exc:
                raise serializers.ValidationError({'acreage': str(exc)}) from exc
            if allocated + acreage > farm_area:
                raise serializers.ValidationError({
                    'acreage': (
                        'Crop acreage exceeds the farm area that remains available.'
                    )
                })
        return attrs

    def get_market_price(self, obj):
        if not obj.crop or not obj.crop.name:
            return 0
        from apps.superadmin.models import DepotCropPricing, DepotTerminal, MarketPriceIndex
        from django.db.models import Q
        c_name = obj.crop.name
        clean_name = c_name.split('(')[0].strip()

        farmer_city = None
        if obj.farm and obj.farm.farmer and obj.farm.farmer.district:
            farmer_city = obj.farm.farmer.district.name.lower()

        market_price = 0.0

        if farmer_city:
            local_dcp = DepotCropPricing.objects.filter(
                crop_index__crop_name__icontains=clean_name,
                terminal_rate__gt=0
            ).filter(
                Q(depot__district__icontains=farmer_city) | Q(depot__location__icontains=farmer_city)
            ).first()
            if local_dcp and local_dcp.terminal_rate and float(local_dcp.terminal_rate) > 0:
                market_price = float(local_dcp.terminal_rate)

            if market_price == 0.0:
                local_terminals = DepotTerminal.objects.filter(
                    Q(district__icontains=farmer_city) | Q(location__icontains=farmer_city)
                )
                for terminal in local_terminals:
                    if isinstance(terminal.available_crops, list):
                        for crop_item in terminal.available_crops:
                            if isinstance(crop_item, dict):
                                item_name = crop_item.get('name', '')
                                try:
                                    price_val = float(crop_item.get('price', 0))
                                except (ValueError, TypeError):
                                    price_val = 0.0
                                if clean_name.lower() in item_name.lower() and price_val > 0:
                                    market_price = price_val
                                    break
                    if market_price > 0:
                        break

        if market_price == 0.0:
            mpi = MarketPriceIndex.objects.filter(crop_name__iexact=c_name).first()
            if not mpi:
                mpi = MarketPriceIndex.objects.filter(crop_name__icontains=clean_name).first()
            if mpi and mpi.base_price and float(mpi.base_price) > 0:
                market_price = float(mpi.base_price)

        if market_price > 0:
            return int(market_price) if market_price.is_integer() else market_price

        # fallback to previous split price
        prev = CropSplit.objects.filter(crop__name=c_name, price_per_mt__gt=0).order_by('-id').first()
        if prev and prev.price_per_mt:
            val = float(prev.price_per_mt)
            return int(val) if val.is_integer() else val
        return 0

    def get_supervisor_ids(self, obj):
        return obj.supervisor_ids_list

    def get_supervisor_names(self, obj):
        return obj.supervisor_names

    def _get_delete_block_reason(self, obj):
        if not hasattr(self, "_crop_split_delete_block_reasons"):
            self._crop_split_delete_block_reasons = {}
        if obj.pk not in self._crop_split_delete_block_reasons:
            from apps.farmer.deletion_rules import crop_split_delete_block_reason

            self._crop_split_delete_block_reasons[obj.pk] = (
                crop_split_delete_block_reason(obj)
            )
        return self._crop_split_delete_block_reasons[obj.pk]

    def get_can_delete(self, obj):
        return self._get_delete_block_reason(obj) is None

    def get_delete_block_reason(self, obj):
        return self._get_delete_block_reason(obj)

    def get_has_actions(self, obj):
        from apps.farmer.views import _get_crop_action_state
        return _get_crop_action_state(obj, obj.farm.farmer)['has_actions']

    def get_action_reasons(self, obj):
        from apps.farmer.views import _get_crop_action_state
        return _get_crop_action_state(obj, obj.farm.farmer)['action_reasons']

    def get_is_permanently_inactive(self, obj):
        from apps.farmer.views import _get_crop_action_state
        return (
            obj.stage == 'Inactive'
            or _get_crop_action_state(obj, obj.farm.farmer)[
                'is_permanently_inactive'
            ]
        )

    def get_can_reactivate(self, obj):
        if obj.stage == 'Inactive':
            return False
        from apps.farmer.views import _get_crop_action_state
        return _get_crop_action_state(obj, obj.farm.farmer)['can_reactivate']

    def to_representation(self, instance):
        ret = super().to_representation(instance)
        batches = ret.get('harvest_batches')
        if batches and isinstance(batches, list):
            from apps.farmer.harvest_batches import normalize_batch_numbers
            ret['harvest_batches'] = normalize_batch_numbers(batches)
        return ret

class FarmActivitySerializer(serializers.ModelSerializer):
    inventory_item = serializers.IntegerField(required=False, write_only=True)
    crop_split_id = serializers.IntegerField(required=False, write_only=True)

    class Meta:
        model = FarmActivity
        fields = '__all__'

    def _cleaned(self, validated_data):
        # Both are mobile/web transport hints only: ConsumptionViewSet reads
        # them straight off request.data (stock decrement + crop tag in notes).
        validated_data.pop('inventory_item', None)
        validated_data.pop('crop_split_id', None)
        return validated_data

    def create(self, validated_data):
        return super().create(self._cleaned(validated_data))

    def update(self, instance, validated_data):
        return super().update(instance, self._cleaned(validated_data))

class FarmTaskSerializer(serializers.ModelSerializer):
    farm_name = serializers.CharField(source='farm.land_name', read_only=True, allow_null=True)
    crop_name = serializers.CharField(source='associated_split.crop.name', read_only=True, allow_null=True)
    task_category_name = serializers.CharField(source='task_category.name', read_only=True, allow_null=True)
    assigned_worker_name = serializers.SerializerMethodField()
    assigned_workers_names = serializers.SerializerMethodField()
    task_date = serializers.DateField(required=False)
    start_date = serializers.DateField(required=False, allow_null=True)
    end_date = serializers.DateField(required=False, allow_null=True)
    
    class Meta:
        model = FarmTask
        fields = '__all__'

    def get_assigned_worker_name(self, obj):
        if obj.assigned_worker:
            return obj.assigned_worker.name
        return None

    def get_assigned_workers_names(self, obj):
        workers = obj.assigned_workers.all()
        if workers.exists():
            return [w.name for w in workers]
        return []

    def to_representation(self, instance):
        for field_name in ('task_date', 'start_date', 'end_date'):
            val = getattr(instance, field_name, None)
            if val and hasattr(val, 'date'):
                setattr(instance, field_name, val.date())
        ret = super().to_representation(instance)
        return ret

from apps.farmer.models import LedgerTransaction, FarmerInventory

class LedgerTransactionSerializer(serializers.ModelSerializer):
    balance_amount = serializers.DecimalField(max_digits=12, decimal_places=2, required=False, write_only=True)
    crop_split_id = serializers.IntegerField(required=False, write_only=True)
    add_to_inventory = serializers.BooleanField(required=False, write_only=True, default=False)
    # Mobile payloads send the FK as `farm_id`; ModelSerializer only exposes `farm`.
    farm_id = serializers.IntegerField(required=False, write_only=True)

    class Meta:
        model = LedgerTransaction
        fields = '__all__'
        read_only_fields = ['farmer', 'created_at']

    def _cleaned(self, validated_data):
        farm_pk = validated_data.pop('farm_id', None)
        if farm_pk and not validated_data.get('farm'):
            validated_data['farm_id'] = farm_pk
        balance_amount = validated_data.pop('balance_amount', None)
        if balance_amount is not None:
            validated_data['balance_due'] = balance_amount
        validated_data.pop('crop_split_id', None)
        validated_data.pop('add_to_inventory', None)
        return validated_data

    def create(self, validated_data):
        return super().create(self._cleaned(validated_data))

    def update(self, instance, validated_data):
        return super().update(instance, self._cleaned(validated_data))

    def to_representation(self, instance):
        # Mirror web financials_sales logic (views.py): paid/balance come from
        # the linked FarmerOutstanding record, falling back to the tags written
        # at sale-create time. Mobile reads these as `paid_amount`/`balance_amount`.
        import re
        from django.db.models import Q
        from apps.farmer.models import FarmerOutstanding

        data = super().to_representation(instance)

        paid_amount = float(instance.amount)
        balance_amount = float(instance.balance_due or 0)

        out_rec = None
        if instance.id:
            out_rec = FarmerOutstanding.objects.filter(
                farmer=instance.farmer
            ).filter(
                Q(invoice_no__startswith=f"Sale #{instance.id}:") |
                Q(invoice_no__regex=rf"Sale #{instance.id}(?!\d)")
            ).first()

        if out_rec:
            paid_amount = float(out_rec.amount_paid)
            balance_amount = max(0.0, float(out_rec.amount_total) - float(out_rec.amount_paid))
        elif instance.tags:
            paid_match = re.search(r'Paid:\s*₹?([\d\.]+)', instance.tags)
            bal_match = re.search(r'Balance:\s*₹?([\d\.]+)', instance.tags)
            if paid_match:
                paid_amount = float(paid_match.group(1))
            if bal_match:
                balance_amount = float(bal_match.group(1))

        data['paid_amount'] = round(paid_amount, 2)
        data['balance_amount'] = round(balance_amount, 2)
        farm = instance.farm
        farm_is_inactive = bool(
            farm
            and (
                str(farm.health_indicator or '').strip().lower() == 'inactive'
                or '[INACTIVE]' in str(farm.notes or '')
                or '[DOWNGRADE_INACTIVE]' in str(farm.notes or '')
            )
        )
        crop_split_id = None
        crop_is_inactive = False
        split_match = re.search(
            r'(?:CropSplit\s*#|Crop\s*Split\s*ID:\s*)(\d+)',
            f'{instance.tags or ""} {instance.description or ""}',
            re.IGNORECASE,
        )
        if split_match:
            from apps.farmer.models import CropSplit

            split = CropSplit.objects.filter(
                id=int(split_match.group(1)),
                farm__farmer=instance.farmer,
            ).select_related('farm').first()
            if split:
                crop_split_id = split.id
                split_farm = split.farm
                split_farm_is_inactive = bool(
                    split_farm
                    and (
                        str(split_farm.health_indicator or '').strip().lower()
                        == 'inactive'
                        or '[INACTIVE]' in str(split_farm.notes or '')
                        or '[DOWNGRADE_INACTIVE]' in str(split_farm.notes or '')
                    )
                )
                farm_is_inactive = farm_is_inactive or split_farm_is_inactive
                crop_is_inactive = (
                    str(split.stage or '').strip().lower() == 'inactive'
                    or split_farm_is_inactive
                )
        data['crop_split_id'] = crop_split_id
        data['farm_is_inactive'] = farm_is_inactive
        data['crop_is_inactive'] = crop_is_inactive
        # Website parity: farm land name cell (financials_sales.html) — mobile
        # reads `farm_name`; without a farm the template falls back to
        # 'General Farm', which the client does.
        data['farm_name'] = instance.farm.land_name if instance.farm else None
        # Website parity: status is derived from the outstanding balance when a
        # linked FarmerOutstanding record exists (views.financials_sales).
        if out_rec:
            if balance_amount <= 0.001:
                data['status'] = 'Received'
            else:
                data['status'] = 'Partial' if paid_amount > 0 else 'Pending'
        return data

class FarmerInventorySerializer(serializers.ModelSerializer):
    class Meta:
        model = FarmerInventory
        fields = '__all__'
        read_only_fields = ['farmer', 'created_at']

from apps.farmer.models import FarmerStaff

class FarmerStaffSerializer(serializers.ModelSerializer):
    joining_date = serializers.DateField(source='date_of_joining', required=False, allow_null=True)
    clear_reporting_manager = serializers.BooleanField(
        write_only=True,
        required=False,
        default=False,
    )
    designation_name = serializers.CharField(
        source='designation.name', read_only=True, allow_null=True
    )

    class Meta:
        model = FarmerStaff
        fields = '__all__'
        read_only_fields = ['farmer', 'created_at', 'user']

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        # Expose the joining_date alias in the serialized output alongside date_of_joining
        if 'joining_date' not in self.fields:
            self.fields['joining_date'] = serializers.DateField(
                source='date_of_joining', required=False, allow_null=True
            )

from apps.superadmin.models import (
    MarketPriceIndex, DepotTerminal, DepotCropPricing, 
    NearbyLocation, LogisticsWorker, RentalEquipment,
    CropBlueprint, BlueprintStage, Guideline, GuidelineCategory,
    DailyPriceHistory
)
from apps.farmer.models import StaffAttendance, StaffAdvance, StaffPayroll

class GuidelineCategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = GuidelineCategory
        fields = '__all__'

class GuidelineSerializer(serializers.ModelSerializer):
    category_name = serializers.CharField(source='category.name', read_only=True)
    
    class Meta:
        model = Guideline
        fields = '__all__'

class StaffAttendanceSerializer(serializers.ModelSerializer):
    class Meta:
        model = StaffAttendance
        fields = '__all__'

class StaffAdvanceSerializer(serializers.ModelSerializer):
    staff_name = serializers.CharField(source='staff.name', read_only=True, allow_null=True)
    is_paid = serializers.SerializerMethodField()
    total_paid_amount = serializers.SerializerMethodField()
    remaining_balance = serializers.SerializerMethodField()
    payment_status = serializers.SerializerMethodField()
    payment_history = serializers.SerializerMethodField()

    class Meta:
        model = StaffAdvance
        fields = '__all__'
        read_only_fields = ('is_paid',)

    def _summary(self, advance):
        from apps.farmer.advance_payments import summarize_staff_advances

        cache = self.context.setdefault('_staff_advance_summaries', {})
        if advance.staff_id not in cache:
            cache[advance.staff_id] = summarize_staff_advances(advance.staff_id)
        return cache[advance.staff_id][advance.pk]

    def get_is_paid(self, advance):
        return self._summary(advance)['remaining_balance'] <= 0

    def get_total_paid_amount(self, advance):
        return self._summary(advance)['total_paid_amount']

    def get_remaining_balance(self, advance):
        return self._summary(advance)['remaining_balance']

    def get_payment_status(self, advance):
        summary = self._summary(advance)
        if summary['total_paid_amount'] <= 0:
            return 'Pending'
        if summary['remaining_balance'] > 0:
            return 'Partially Paid'
        return 'Fully Paid'

    def get_payment_history(self, advance):
        return self._summary(advance)['payment_history']

class StaffPayrollSerializer(serializers.ModelSerializer):
    employee_name = serializers.CharField(source='staff.name', read_only=True, allow_null=True)
    class Meta:
        model = StaffPayroll
        fields = '__all__'

class BlueprintStageSerializer(serializers.ModelSerializer):
    class Meta:
        model = BlueprintStage
        fields = '__all__'

class CropBlueprintSerializer(serializers.ModelSerializer):
    stages = BlueprintStageSerializer(many=True, read_only=True)
    
    class Meta:
        model = CropBlueprint
        fields = '__all__'

class MarketPriceIndexSerializer(serializers.ModelSerializer):
    class Meta:
        model = MarketPriceIndex
        fields = '__all__'

class DailyPriceHistorySerializer(serializers.ModelSerializer):
    market_name = serializers.CharField(source='depot.name', read_only=True)
    crop_name = serializers.CharField(source='crop_index.crop_name', read_only=True)

    class Meta:
        model = DailyPriceHistory
        fields = ['id', 'depot', 'market_name', 'crop_index', 'crop_name', 'price', 'date']

class DepotTerminalSerializer(serializers.ModelSerializer):
    class Meta:
        model = DepotTerminal
        fields = '__all__'

class DepotCropPricingSerializer(serializers.ModelSerializer):
    depot_name = serializers.CharField(source='depot.name', read_only=True)
    depot_terminal_id = serializers.CharField(source='depot.terminal_id', read_only=True)
    location = serializers.CharField(source='depot.location', read_only=True)
    distance_km = serializers.DecimalField(source='depot.distance_km', max_digits=8, decimal_places=2, read_only=True)
    demand_level = serializers.CharField(source='depot.demand_level', read_only=True)
    sourcing_active = serializers.BooleanField(source='depot.sourcing_active', read_only=True)
    
    crop_name = serializers.CharField(source='crop_index.crop_name', read_only=True)
    base_price = serializers.DecimalField(source='crop_index.base_price', max_digits=12, decimal_places=2, read_only=True)
    
    sourced_quote = serializers.SerializerMethodField()
    net_margin = serializers.SerializerMethodField()

    class Meta:
        model = DepotCropPricing
        fields = [
            'id', 'depot', 'crop_index', 'terminal_rate', 'markup_offset', 'trading_restricted',
            'depot_name', 'depot_terminal_id', 'location', 'distance_km', 'demand_level', 'sourcing_active',
            'crop_name', 'base_price', 'sourced_quote', 'net_margin'
        ]
        
    def get_sourced_quote(self, obj):
        if obj.trading_restricted:
            return None
        return float(obj.terminal_rate) + float(obj.markup_offset)
        
    def get_net_margin(self, obj):
        if obj.trading_restricted:
            return None
        return float(obj.markup_offset)

class NearbyLocationSerializer(serializers.ModelSerializer):
    class Meta:
        model = NearbyLocation
        fields = '__all__'

class LogisticsWorkerSerializer(serializers.ModelSerializer):
    class Meta:
        model = LogisticsWorker
        fields = '__all__'

class RentalEquipmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = RentalEquipment
        fields = '__all__'

class CropHarvestSerializer(serializers.Serializer):
    yield_tons = serializers.DecimalField(max_digits=10, decimal_places=2, required=True, min_value=Decimal('0.01'))
    price_per_mt = serializers.DecimalField(max_digits=10, decimal_places=2, required=False, allow_null=True)
    total_sale_value = serializers.DecimalField(max_digits=12, decimal_places=2, required=False, allow_null=True)
    batches_json = serializers.JSONField(required=False, allow_null=True, help_text='List of harvest batch objects')

from apps.farmer.models import FarmerCustomer, FarmerVendor, FarmerOutstanding

class FarmerCustomerSerializer(serializers.ModelSerializer):
    state = serializers.CharField(max_length=100, required=False, allow_blank=True, write_only=True, help_text="State ID or Name")
    district = serializers.CharField(max_length=100, required=False, allow_blank=True, write_only=True, help_text="District ID or Name")
    pincode = serializers.CharField(max_length=20, required=False, allow_blank=True, write_only=True)

    class Meta:
        model = FarmerCustomer
        fields = '__all__'
        read_only_fields = ['farmer', 'created_at']

    @staticmethod
    def _lookup_state(value):
        """Return (state_id, state_name); legacy name values resolve to IDs."""
        from apps.superadmin.models import State
        if not value:
            return '', ''
        value = str(value)
        if value.isdigit():
            s = State.objects.filter(id=value).first()
            return value, (s.name if s else '')
        s = State.objects.filter(name__iexact=value).first()
        return (str(s.id) if s else value), (s.name if s else value)

    @staticmethod
    def _lookup_district(value):
        """Return (district_id, district_name); legacy name values resolve to IDs."""
        from apps.superadmin.models import City
        if not value:
            return '', ''
        value = str(value)
        if value.isdigit():
            c = City.objects.filter(id=value).first()
            return value, (c.name if c else '')
        c = City.objects.filter(name__iexact=value).first()
        return (str(c.id) if c else value), (c.name if c else value)

    def _farmer_profile(self):
        request = self.context.get('request')
        if not request or not getattr(request.user, 'is_authenticated', False):
            return None
        user = request.user
        if hasattr(user, 'staff_profile') and user.staff_profile:
            return user.staff_profile.farmer
        if hasattr(user, 'profile'):
            return user.profile
        return None

    def _validate_document(self, validated_data):
        if 'document' not in validated_data:
            return
        doc = validated_data['document']
        if doc is None:
            return
        profile = self._farmer_profile()
        if profile and doc.farmer_id != profile.id:
            raise serializers.ValidationError({'document': 'Invalid document.'})

    def to_representation(self, instance):
        ret = super().to_representation(instance)
        addr = instance.address or ''
        state, district, pincode = '', '', ''
        # Legacy API rows store state|district|pincode in address (website keeps
        # values in model columns with address as free text) — support both.
        if addr and '|' in addr:
            parts = addr.split('|')
            if len(parts) >= 3:
                state, district, pincode = parts[0], parts[1], parts[2]
        if not state:
            state = instance.state or ''
        if not district:
            district = instance.district or ''
        if not pincode:
            pincode = instance.pincode or ''
        state_id, state_name = self._lookup_state(state)
        district_id, district_name = self._lookup_district(district)
        ret['state'] = state_id
        ret['district'] = district_id
        ret['pincode'] = pincode
        ret['state_name'] = state_name
        ret['district_name'] = district_name
        ret['document_type'] = instance.document.category if instance.document else ''
        ret['document_file'] = instance.document.file.name if instance.document and instance.document.file else ''
        # Website-formatted address (street, district, state, pincode)
        addr_parts = []
        if addr and '|' not in addr:
            addr_parts.append(addr.strip())
        if district_name:
            addr_parts.append(district_name)
        if state_name:
            addr_parts.append(state_name)
        if pincode:
            addr_parts.append(str(pincode).strip())
        ret['formatted_address'] = ', '.join(a for a in addr_parts if a) if addr_parts else (addr or '')
        return ret

    def create(self, validated_data):
        self._validate_document(validated_data)
        # Website parity (add_customer view): state/district/pincode in model
        # columns, address kept as free text.
        validated_data['state'] = self._lookup_state(validated_data.pop('state', '') or '')[0]
        validated_data['district'] = self._lookup_district(validated_data.pop('district', '') or '')[0]
        validated_data['pincode'] = validated_data.pop('pincode', '') or ''
        return super().create(validated_data)

    def update(self, instance, validated_data):
        self._validate_document(validated_data)
        if 'state' in validated_data:
            validated_data['state'] = self._lookup_state(validated_data.pop('state') or '')[0]
        if 'district' in validated_data:
            validated_data['district'] = self._lookup_district(validated_data.pop('district') or '')[0]
        if 'pincode' in validated_data:
            validated_data['pincode'] = validated_data.pop('pincode') or ''
        return super().update(instance, validated_data)

class FarmerVendorSerializer(serializers.ModelSerializer):
    state = serializers.CharField(max_length=100, required=False, allow_blank=True, help_text="State ID or Name")
    district = serializers.CharField(max_length=100, required=False, allow_blank=True, help_text="District ID or Name")

    class Meta:
        model = FarmerVendor
        fields = '__all__'
        read_only_fields = ['farmer', 'created_at']

    @staticmethod
    def _state_name(value):
        # Website parity (vendor view): select posts State.id, stored as name.
        from apps.superadmin.models import State
        if not value:
            return ''
        value = str(value)
        if value.isdigit():
            s = State.objects.filter(id=value).first()
            return s.name if s else value
        return value

    @staticmethod
    def _district_name(value):
        # Website parity (vendor view): select posts City.id, stored as name.
        from apps.superadmin.models import City
        if not value:
            return ''
        value = str(value)
        if value.isdigit():
            c = City.objects.filter(id=value).first()
            return c.name if c else value
        return value

    def _farmer_profile(self):
        request = self.context.get('request')
        if not request or not getattr(request.user, 'is_authenticated', False):
            return None
        user = request.user
        if hasattr(user, 'staff_profile') and user.staff_profile:
            return user.staff_profile.farmer
        if hasattr(user, 'profile'):
            return user.profile
        return None

    def _validate_document(self, validated_data):
        if 'document' not in validated_data:
            return
        doc = validated_data['document']
        if doc is None:
            return
        profile = self._farmer_profile()
        if profile and doc.farmer_id != profile.id:
            raise serializers.ValidationError({'document': 'Invalid document.'})

    def to_representation(self, instance):
        ret = super().to_representation(instance)
        ret['document_type'] = instance.document.category if instance.document else ''
        ret['document_file'] = instance.document.file.name if instance.document and instance.document.file else ''
        # Website-formatted address (address, district, state, pincode)
        addr_parts = []
        if instance.address:
            addr_parts.append(instance.address.strip())
        if instance.district:
            addr_parts.append(str(instance.district).strip())
        if instance.state:
            addr_parts.append(str(instance.state).strip())
        if instance.pincode:
            addr_parts.append(str(instance.pincode).strip())
        ret['formatted_address'] = ', '.join(a for a in addr_parts if a) if addr_parts else ''
        return ret

    def create(self, validated_data):
        self._validate_document(validated_data)
        validated_data['state'] = self._state_name(validated_data.get('state', ''))
        validated_data['district'] = self._district_name(validated_data.get('district', ''))
        return super().create(validated_data)

    def update(self, instance, validated_data):
        self._validate_document(validated_data)
        if 'state' in validated_data:
            validated_data['state'] = self._state_name(validated_data.get('state', ''))
        if 'district' in validated_data:
            validated_data['district'] = self._district_name(validated_data.get('district', ''))
        return super().update(instance, validated_data)

class FarmerOutstandingSerializer(serializers.ModelSerializer):
    customer_name = serializers.CharField(source='customer.name', read_only=True, allow_null=True)
    balance_due = serializers.SerializerMethodField()

    class Meta:
        model = FarmerOutstanding
        fields = '__all__'
        read_only_fields = ['farmer', 'created_at']

    def get_balance_due(self, obj):
        return round(float(obj.amount_total) - float(obj.amount_paid), 2)

class CropSellSerializer(serializers.Serializer):
    split_id = serializers.IntegerField(required=False, allow_null=True, help_text='Crop Split ID')
    yield_tons = serializers.DecimalField(max_digits=10, decimal_places=2, required=False, allow_null=True, min_value=Decimal('0.01'), help_text='Quantity to sell in tons')
    price_per_mt = serializers.DecimalField(max_digits=10, decimal_places=2, required=False, allow_null=True, min_value=Decimal('0.01'), help_text='Rate per metric ton')
    total_sale_value = serializers.DecimalField(max_digits=12, decimal_places=2, required=False, allow_null=True, min_value=Decimal('0.01'), help_text='Total amount for this sale')
    customer_name = serializers.CharField(required=False, allow_blank=True, help_text='Customer name or Direct Customer')
    direct_customer_name = serializers.CharField(required=False, allow_blank=True, help_text='Optional name for a direct customer')
    direct_customer_phone = serializers.CharField(required=False, allow_blank=True, help_text='Optional 10 to 13 digit phone for a direct customer')
    paid_amount = serializers.DecimalField(max_digits=12, decimal_places=2, required=False, allow_null=True, default=None, min_value=0, help_text='Amount already paid by the customer')
    batch_index = serializers.IntegerField(required=False, allow_null=True, min_value=0, help_text='Index of the batch to mark as sold')
    unit = serializers.CharField(required=False, allow_blank=True, default='', help_text='Unit of measurement (e.g. MT, Kg, Ton)')
    quality = serializers.CharField(required=False, allow_blank=True, default='', help_text='Quality grade of the batch')
    payment_method = serializers.CharField(required=False, allow_blank=True, default='Cash', help_text='Payment method (Cash, UPI, Bank Transfer, Credit)')
    payment_status = serializers.CharField(required=False, allow_blank=True, default='', help_text='Payment status (Received, Pending)')

    def to_internal_value(self, data):
        # Support both web parameter names (yield, price, total, paid, customer) and DRF names
        data = data.copy() if hasattr(data, 'copy') else dict(data)
        if 'yield' in data and 'yield_tons' not in data:
            data['yield_tons'] = data['yield']
        if 'price' in data and 'price_per_mt' not in data:
            data['price_per_mt'] = data['price']
        if 'total' in data and 'total_sale_value' not in data:
            data['total_sale_value'] = data['total']
        if 'paid' in data and 'paid_amount' not in data:
            data['paid_amount'] = data['paid']
        if 'customer' in data and 'customer_name' not in data:
            data['customer_name'] = data['customer']
        return super().to_internal_value(data)

    def validate(self, attrs):
        if attrs.get('yield_tons') is None:
            raise serializers.ValidationError({'yield_tons': 'Enter a valid quantity to sell.', 'error': 'Enter a valid quantity to sell.'})
        return attrs

class FarmerDocumentSerializer(serializers.ModelSerializer):
    file_url = serializers.SerializerMethodField()
    file_size_display = serializers.SerializerMethodField()

    class Meta:
        from apps.superadmin.models import Document
        model = Document
        fields = ['id', 'title', 'category', 'description', 'file', 'file_url', 'file_size_bytes', 'file_size_display', 'file_type', 'uuid_token', 'created_at', 'updated_at']
        read_only_fields = ['id', 'uuid_token', 'file_size_bytes', 'file_type', 'created_at', 'updated_at']

    def get_file_url(self, obj):
        if obj.file:
            request = self.context.get('request')
            if request:
                return request.build_absolute_uri(obj.file.url)
            return obj.file.url
        return None

    def get_file_size_display(self, obj):
        size = obj.file_size_bytes or 0
        if size < 1024:
            return f'{size} B'
        elif size < 1024 * 1024:
            return f'{size / 1024:.1f} KB'
        else:
            return f'{size / (1024 * 1024):.1f} MB'


class DocumentCategorySerializer(serializers.ModelSerializer):
    class Meta:
        from apps.superadmin.models import DocumentCategory
        model = DocumentCategory
        fields = ['id', 'document_type', 'name', 'description', 'is_active']
        read_only_fields = ['id']


class FarmDashboardSerializer(serializers.Serializer):
    """Full farm dashboard data — same as what the web Farm Profile modal shows."""
    id = serializers.IntegerField()
    land_name = serializers.CharField()
    total_area = serializers.CharField()
    latitude = serializers.CharField(allow_null=True)
    longitude = serializers.CharField(allow_null=True)
    health_indicator = serializers.CharField()
    crop_count = serializers.IntegerField()
    splits = CropSplitSerializer(many=True)
    total_budget = serializers.FloatField()
    total_consumption_value = serializers.FloatField()
