import re

from django import forms
from django.core.exceptions import ValidationError
from django.core.validators import FileExtensionValidator

from apps.superadmin.models import City, State, Taluk


# Verhoeff multiplication and permutation tables for the Aadhaar check digit.
_VERHOEFF_MULTIPLICATION = (
    (0, 1, 2, 3, 4, 5, 6, 7, 8, 9),
    (1, 2, 3, 4, 0, 6, 7, 8, 9, 5),
    (2, 3, 4, 0, 1, 7, 8, 9, 5, 6),
    (3, 4, 0, 1, 2, 8, 9, 5, 6, 7),
    (4, 0, 1, 2, 3, 9, 5, 6, 7, 8),
    (5, 9, 8, 7, 6, 0, 4, 3, 2, 1),
    (6, 5, 9, 8, 7, 1, 0, 4, 3, 2),
    (7, 6, 5, 9, 8, 2, 1, 0, 4, 3),
    (8, 7, 6, 5, 9, 3, 2, 1, 0, 4),
    (9, 8, 7, 6, 5, 4, 3, 2, 1, 0),
)
_VERHOEFF_PERMUTATION = (
    (0, 1, 2, 3, 4, 5, 6, 7, 8, 9),
    (1, 5, 7, 6, 2, 8, 3, 0, 9, 4),
    (5, 8, 0, 3, 7, 9, 6, 1, 4, 2),
    (8, 9, 1, 6, 0, 4, 3, 5, 2, 7),
    (9, 4, 5, 3, 1, 2, 6, 8, 7, 0),
    (4, 2, 8, 6, 5, 7, 3, 9, 0, 1),
    (2, 7, 9, 3, 8, 0, 6, 4, 1, 5),
    (7, 0, 4, 6, 9, 1, 3, 2, 5, 8),
)


def clean_aadhaar_number(value):
    value = value.strip()
    if not re.fullmatch(r'[2-9][0-9]{11}', value):
        raise ValidationError('Enter a 12-digit Aadhaar number starting with 2–9.')
    checksum = 0
    for position, digit in enumerate(reversed(value)):
        permuted = _VERHOEFF_PERMUTATION[position % 8][int(digit)]
        checksum = _VERHOEFF_MULTIPLICATION[checksum][permuted]
    if checksum:
        raise ValidationError('The Aadhaar check digit is invalid. Check the number on your card.')
    return value


def clean_udyam_number(value):
    value = value.strip().upper()
    if not re.fullmatch(r'UDYAM-[A-Z]{2}-[0-9]{2}-[0-9]{7}', value):
        raise ValidationError('Enter the Udyam registration number in the format UDYAM-XX-00-0000000.')
    return value


class ProfileContactForm(forms.Form):
    name = forms.CharField(max_length=150, label='Full name')
    mobile_number = forms.RegexField(
        r'^[0-9]{10}$', label='Mobile number', required=False,
        error_messages={'invalid': 'Enter a 10-digit mobile number.'},
    )
    email = forms.EmailField(required=False, max_length=100)
    date_of_birth = forms.DateField(required=False)

    def __init__(self, *args, require_mobile=False, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields['mobile_number'].required = require_mobile


class FarmerKYCForm(forms.Form):
    farmer_type = forms.ChoiceField(choices=[('individual', 'Individual'), ('company', 'Company')])
    full_name = forms.CharField(max_length=150)
    guardian_name = forms.CharField(max_length=100, label="Father's / husband's name")
    gender = forms.ChoiceField(choices=[('Male', 'Male'), ('Female', 'Female'), ('Other', 'Other')])
    date_of_birth = forms.DateField(required=False)
    mobile_number = forms.RegexField(
        r'^[0-9]{10}$', label='Mobile number',
        error_messages={'invalid': 'Enter a 10-digit mobile number.'},
    )
    aadhaar_number = forms.CharField()
    pan_number = forms.CharField(required=False, max_length=20)
    pmkisan_id = forms.CharField(required=False, max_length=50)
    educational_qualification = forms.CharField(required=False, max_length=150)
    state = forms.ModelChoiceField(queryset=State.objects.all(), empty_label=None)
    district = forms.ModelChoiceField(queryset=City.objects.all(), empty_label=None)
    taluka = forms.CharField(max_length=255, label='Taluka / tehsil / block')
    village = forms.CharField(max_length=100)
    pincode = forms.RegexField(
        r'^[1-9][0-9]{5}$', error_messages={'invalid': 'Enter a 6-digit pincode starting with 1–9.'},
    )
    address = forms.CharField()
    company_name = forms.CharField(required=False, max_length=255)
    company_mobile_number = forms.RegexField(
        r'^[0-9]{10}$', required=False,
        error_messages={'invalid': 'Enter a 10-digit company mobile number.'},
    )
    msme_number = forms.CharField(required=False, max_length=100)
    msme_certificate = forms.FileField(
        required=False, validators=[FileExtensionValidator(['pdf', 'jpg', 'jpeg', 'png'])],
    )

    def __init__(self, data, files, *, profile):
        super().__init__(data, files)
        self.company = data.get('farmer_type') == 'company'
        if self.company:
            for field in ('company_name', 'company_mobile_number', 'msme_number'):
                self.fields[field].required = True
            self.fields['msme_certificate'].required = not bool(profile.msme_certificate)
        else:
            for field in ('company_name', 'company_mobile_number', 'msme_number', 'msme_certificate'):
                del self.fields[field]

    def clean_msme_certificate(self):
        certificate = self.cleaned_data.get('msme_certificate')
        if certificate and certificate.size > 10 * 1024 * 1024:
            raise forms.ValidationError('The MSME certificate must be 10 MB or smaller.')
        return certificate

    def clean_aadhaar_number(self):
        return clean_aadhaar_number(self.cleaned_data['aadhaar_number'])

    def clean_msme_number(self):
        return clean_udyam_number(self.cleaned_data['msme_number'])

    def clean(self):
        data = super().clean()
        state, district = data.get('state'), data.get('district')
        if state and district and district.state_id != state.pk:
            self.add_error('district', 'Select a district in the chosen state.')
        elif district and data.get('taluka'):
            value = data['taluka']
            taluks = Taluk.objects.filter(city=district)
            taluk = taluks.filter(pk=value).first() if value.isdecimal() else taluks.filter(name__iexact=value).first()
            if taluk is None:
                self.add_error('taluka', 'Select a taluka in the chosen district.')
            else:
                data['taluka'] = taluk.name
        return data
