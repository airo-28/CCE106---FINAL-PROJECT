import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/services/business_rules.dart';
import '../../data/services/psgc_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_draft_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/shared.dart';

class PickupDeliveryPage extends StatefulWidget {
  const PickupDeliveryPage({super.key});

  @override
  State<PickupDeliveryPage> createState() => _PickupDeliveryPageState();
}

class _PickupDeliveryPageState extends State<PickupDeliveryPage> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _scheduleError;

  bool _isNewAddress = false;
  final _addressFormKey = GlobalKey<FormState>();
  final _streetController = TextEditingController();
  final _landmarkController = TextEditingController();

  List<PSGCItem> _provinces = [];
  List<PSGCItem> _municipalities = [];
  List<PSGCItem> _barangays = [];
  PSGCItem? _selectedProvince;
  PSGCItem? _selectedMunicipality;
  PSGCItem? _selectedBarangay;

  @override
  void initState() {
    super.initState();
    final draft = context.read<OrderDraftProvider>();
    final user = context.read<AuthProvider>().currentUser;

    if (draft.scheduledAt != null) {
      _selectedDate = draft.scheduledAt;
      _selectedTime = TimeOfDay.fromDateTime(draft.scheduledAt!);
    } else {
      final now = DateTime.now().add(const Duration(hours: 2));
      _selectedDate = DateTime(now.year, now.month, now.day);
      _selectedTime = TimeOfDay(hour: now.hour, minute: now.minute);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (draft.scheduledAt == null) {
        _updateScheduleTime();
      }
      if (draft.selectedAddress == null &&
          user != null &&
          user.savedAddresses.isNotEmpty) {
        draft.setAddress(user.savedAddresses.first);
      }
    });

    _loadPSGC();
  }

  @override
  void dispose() {
    _streetController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  Future<void> _loadPSGC() async {
    final provs = await PSGCService.getProvinces();
    if (!mounted) return;
    setState(() {
      _provinces = provs;
      final cot = provs.where((p) => p.name.contains('Cotabato')).firstOrNull;
      if (cot != null) _onProvinceChanged(cot);
    });
  }

  Future<void> _onProvinceChanged(PSGCItem? prov) async {
    if (prov == null) return;
    setState(() {
      _selectedProvince = prov;
      _selectedMunicipality = null;
      _selectedBarangay = null;
      _municipalities = [];
      _barangays = [];
    });
    final muns = await PSGCService.getCitiesMunicipalities(prov.code);
    if (!mounted) return;
    setState(() {
      _municipalities = muns;
      final tulunan = muns
          .where((m) => m.name.toLowerCase() == 'tulunan')
          .firstOrNull;
      if (tulunan != null) _onMunicipalityChanged(tulunan);
    });
  }

  Future<void> _onMunicipalityChanged(PSGCItem? mun) async {
    if (mun == null) return;
    setState(() {
      _selectedMunicipality = mun;
      _selectedBarangay = null;
      _barangays = [];
    });
    final brgys = await PSGCService.getBarangays(mun.code);
    if (!mounted) return;
    setState(() {
      _barangays = brgys;
      if (brgys.isNotEmpty) _selectedBarangay = brgys.first;
    });
  }

  void _updateScheduleTime() {
    if (_selectedDate == null || _selectedTime == null) return;

    final combined = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    final error = BusinessRules.validateSchedule(combined);
    setState(() => _scheduleError = error);

    if (error == null) {
      context.read<OrderDraftProvider>().setScheduledAt(combined);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 30)),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
      _updateScheduleTime();
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() => _selectedTime = picked);
      _updateScheduleTime();
    }
  }

  void _saveNewAddressAndSelect() {
    if (!(_addressFormKey.currentState?.validate() ?? false)) return;
    if (_selectedProvince == null ||
        _selectedMunicipality == null ||
        _selectedBarangay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select province, municipality, and barangay'),
        ),
      );
      return;
    }

    final newAddr = Address(
      id: const Uuid().v4(),
      province: _selectedProvince!.name,
      municipality: _selectedMunicipality!.name,
      barangay: _selectedBarangay!.name,
      street: _streetController.text.trim(),
      landmark: _landmarkController.text.trim(),
    );

    context.read<AuthProvider>().addAddress(newAddr);
    context.read<OrderDraftProvider>().setAddress(newAddr);
    setState(() => _isNewAddress = false);
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<OrderDraftProvider>();
    final savedAddresses = context.select<AuthProvider, List<Address>>(
      (a) => a.currentUser?.savedAddresses ?? const [],
    );
    if (draft.selectedAddress == null && savedAddresses.length == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && draft.selectedAddress == null) {
          draft.setAddress(savedAddresses.first);
        }
      });
    }
    final deliveryFee = context.select<ServicesProvider, double>(
      (s) => s.deliveryFee,
    );

    final isNextEnabled = draft.isStep2Valid && _scheduleError == null;

    return Scaffold(
      appBar: const WashNowAppBar(title: 'Pickup & Delivery'),
      body: SafeArea(
        child: Column(
          children: [
            const BookingStepHeader(currentStep: 2),
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.page,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Pickup method'),
                    const SizedBox(height: AppSpacing.sm),
                    _MethodChoiceCard(
                      key: const ValueKey('pickup-home-card'),
                      title: 'Home pickup',
                      description: 'Pickup from your address',
                      icon: Icons.home_outlined,
                      detail: 'Free',
                      selected: draft.pickupMethod == PickupMethod.homePickup,
                      onTap: () =>
                          draft.setPickupMethod(PickupMethod.homePickup),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MethodChoiceCard(
                      key: const ValueKey('pickup-dropoff-card'),
                      title: 'Drop-off at shop',
                      description: 'Bring laundry to the shop',
                      icon: Icons.store_outlined,
                      detail: 'Free',
                      selected:
                          draft.pickupMethod == PickupMethod.dropOffAtShop,
                      onTap: () =>
                          draft.setPickupMethod(PickupMethod.dropOffAtShop),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    const SectionHeader(title: 'Return method'),
                    const SizedBox(height: AppSpacing.sm),
                    _MethodChoiceCard(
                      key: const ValueKey('return-delivery-card'),
                      title: 'Delivery',
                      description: 'Return to your address',
                      icon: Icons.delivery_dining_outlined,
                      detail: '+ ${Formatters.peso(deliveryFee)}',
                      selected: draft.returnMethod == ReturnMethod.delivery,
                      onTap: () => draft.setReturnMethod(ReturnMethod.delivery),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _MethodChoiceCard(
                      key: const ValueKey('return-shop-card'),
                      title: 'Shop pickup',
                      description: 'Pick up at the shop',
                      icon: Icons.storefront_outlined,
                      detail: 'Free',
                      selected: draft.returnMethod == ReturnMethod.shopPickup,
                      onTap: () =>
                          draft.setReturnMethod(ReturnMethod.shopPickup),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    const SectionHeader(
                      title: 'Schedule Date & Time',
                      subtitle: 'Past dates and past times today are disabled.',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: SecondaryButton(
                            icon: Icons.calendar_month_outlined,
                            label: _selectedDate != null
                                ? Formatters.date(_selectedDate!)
                                : 'Select Date',
                            onPressed: _pickDate,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: SecondaryButton(
                            icon: Icons.access_time,
                            label: _selectedTime != null
                                ? _selectedTime!.format(context)
                                : 'Select Time',
                            onPressed: _pickTime,
                          ),
                        ),
                      ],
                    ),

                    if (_scheduleError != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        backgroundColor: AppColors.errorSurface,
                        borderColor: AppColors.error.withAlpha(80),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 18,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _scheduleError!,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: AppSpacing.xl),

                    if (draft.needsAddress) ...[
                      SectionHeader(
                        title: 'Address in Tulunan',
                        trailing: savedAddresses.isNotEmpty
                            ? TextButton.icon(
                                icon: Icon(
                                  _isNewAddress ? Icons.list : Icons.add,
                                  size: 16,
                                ),
                                label: Text(
                                  _isNewAddress ? 'Choose Saved' : 'Add New',
                                ),
                                onPressed: () => setState(
                                  () => _isNewAddress = !_isNewAddress,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (!_isNewAddress && savedAddresses.isNotEmpty) ...[
                        ...savedAddresses.map((addr) {
                          final isSelected =
                              draft.selectedAddress?.id == addr.id;
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: AppCard(
                              selected: isSelected,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              onTap: () => draft.setAddress(addr),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                ),
                                leading: Icon(
                                  Icons.location_on_outlined,
                                  color: isSelected
                                      ? AppColors.cobalt
                                      : AppColors.textMuted,
                                ),
                                title: Text(
                                  addr.displayShort,
                                  style: AppTextStyles.bodyMedium,
                                ),
                                subtitle: addr.landmark.isNotEmpty
                                    ? Text(
                                        'Landmark: ${addr.landmark}',
                                        style: AppTextStyles.label,
                                      )
                                    : null,
                                trailing: Radio<String>(
                                  value: addr.id,
                                  groupValue: draft.selectedAddress?.id,
                                  onChanged: (_) => draft.setAddress(addr),
                                ),
                              ),
                            ),
                          );
                        }),
                      ] else ...[
                        AppCard(
                          child: Form(
                            key: _addressFormKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Enter Address Details',
                                  style: AppTextStyles.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                DropdownButtonFormField<PSGCItem>(
                                  isExpanded: true,
                                  initialValue: _selectedProvince,
                                  decoration: const InputDecoration(
                                    labelText: 'Province',
                                  ),
                                  items: _provinces
                                      .map(
                                        (p) => DropdownMenuItem(
                                          value: p,
                                          child: Text(
                                            p.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: _onProvinceChanged,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                DropdownButtonFormField<PSGCItem>(
                                  isExpanded: true,
                                  initialValue: _selectedMunicipality,
                                  decoration: const InputDecoration(
                                    labelText: 'Municipality',
                                  ),
                                  items: _municipalities
                                      .map(
                                        (m) => DropdownMenuItem(
                                          value: m,
                                          child: Text(
                                            m.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: _onMunicipalityChanged,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                DropdownButtonFormField<PSGCItem>(
                                  isExpanded: true,
                                  initialValue: _selectedBarangay,
                                  decoration: const InputDecoration(
                                    labelText: 'Barangay',
                                  ),
                                  items: _barangays
                                      .map(
                                        (b) => DropdownMenuItem(
                                          value: b,
                                          child: Text(
                                            b.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (b) =>
                                      setState(() => _selectedBarangay = b),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextFormField(
                                  controller: _streetController,
                                  decoration: const InputDecoration(
                                    labelText: 'Street / House No.',
                                  ),
                                  validator: (v) =>
                                      Validators.required(v, 'Street'),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextFormField(
                                  controller: _landmarkController,
                                  decoration: const InputDecoration(
                                    labelText: 'Landmark',
                                  ),
                                  validator: (v) =>
                                      Validators.required(v, 'Landmark'),
                                ),
                                const SizedBox(height: AppSpacing.base),
                                PrimaryButton(
                                  label: 'Save and Use Address',
                                  onPressed: _saveNewAddressAndSelect,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),

            // Bottom Bar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Estimated total',
                            style: AppTextStyles.label,
                          ),
                          Text(
                            'Delivery fee: ${Formatters.peso(draft.deliveryFee)}',
                            style: AppTextStyles.label,
                          ),
                          CountUpNumber(
                            value: draft.total,
                            builder: Formatters.peso,
                            style: AppTextStyles.figureLarge.copyWith(
                              color: AppColors.cobalt,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PrimaryButton(
                      label: 'Next',
                      icon: Icons.arrow_forward,
                      isFullWidth: false,
                      onPressed: isNextEnabled
                          ? () =>
                                Navigator.of(context)
                                    .pushNamed(Routes.checkoutPayment)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodChoiceCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  const _MethodChoiceCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.detail,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = selected ? AppColors.cobalt : AppColors.textMuted;

    return AppCard(
      key: key,
      selected: selected,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Semantics(
        button: true,
        selected: selected,
        label: detail == null ? title : '$title, $detail',
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.cobaltTint
                      : AppColors.surfaceRaised,
                  borderRadius: AppRadius.controlAll,
                ),
                child: Icon(icon, size: 21, color: accent),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
              if (detail != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.aquaTint,
                    borderRadius: AppRadius.tagAll,
                  ),
                  child: Text(
                    detail!,
                    maxLines: 1,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: AppSpacing.sm),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: accent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
