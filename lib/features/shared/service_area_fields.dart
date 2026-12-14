import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../data/services/psgc_service.dart';
import 'loading_skeleton.dart';

/// Location fields for the fixed service area (Tulunan, Cotabato).
///
/// Province and municipality are read-only so customers can never pick another
/// place; only the barangay is selectable and its list is always Tulunan's.
class ServiceAreaFields extends StatelessWidget {
  final List<PSGCItem> barangays;
  final PSGCItem? selectedBarangay;
  final ValueChanged<PSGCItem?> onBarangayChanged;
  final bool isLoadingBarangays;
  final String? Function(PSGCItem?)? validator;

  const ServiceAreaFields({
    super.key,
    required this.barangays,
    required this.selectedBarangay,
    required this.onBarangayChanged,
    this.isLoadingBarangays = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _FixedLocationField(
          key: ValueKey('service-area-province'),
          label: 'Province',
          value: AppConfig.serviceProvinceDisplayName,
        ),
        const SizedBox(height: AppSpacing.md),
        const _FixedLocationField(
          key: ValueKey('service-area-municipality'),
          label: 'Municipality',
          value: AppConfig.serviceMunicipalityName,
        ),
        const SizedBox(height: AppSpacing.md),
        if (isLoadingBarangays)
          const LoadingSkeleton(height: 48, borderRadius: AppRadius.control)
        else
          DropdownButtonFormField<PSGCItem>(
            isExpanded: true,
            initialValue: selectedBarangay,
            decoration: const InputDecoration(labelText: 'Barangay'),
            items: barangays
                .map(
                  (b) => DropdownMenuItem(
                    value: b,
                    child: Text(b.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: onBarangayChanged,
            validator: validator,
          ),
      ],
    );
  }
}

class _FixedLocationField extends StatelessWidget {
  final String label;
  final String value;

  const _FixedLocationField({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.surfaceRaised,
        suffixIcon: const Icon(
          Icons.lock_outline,
          size: 16,
          color: AppColors.textMuted,
        ),
      ),
      child: Text(value, style: AppTextStyles.bodyMedium),
    );
  }
}
