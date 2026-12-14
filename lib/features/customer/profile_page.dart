import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/services/psgc_service.dart';
import '../../providers/auth_provider.dart';
import '../shared/shared.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final int _navIndex = 2;

  void _onNavigationItemTapped(int index) {
    if (index == _navIndex) return;
    if (index == 0) {
      Navigator.of(context).pushReplacementNamed(Routes.home);
    } else if (index == 1) {
      Navigator.of(context).pushReplacementNamed(Routes.orderHistory);
    }
  }

  void _showAddressBottomSheet([Address? existing]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddressFormSheet(
        existingAddress: existing,
        onSave: (address) {
          final auth = context.read<AuthProvider>();
          if (existing == null) {
            auth.addAddress(address);
          } else {
            auth.updateAddress(address);
          }
          Navigator.of(ctx).pop();
        },
      ),
    );
  }

  void _confirmDeleteAddress(Address address) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Address'),
        content: Text(
          'Are you sure you want to remove "${address.displayShort}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              context.read<AuthProvider>().removeAddress(address.id);
              Navigator.of(ctx).pop();
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    final auth = context.read<AuthProvider>();
    await auth.logout();
    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(Routes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthProvider, AppUser?>((a) => a.currentUser);

    if (user == null) {
      return const Scaffold(
        body: EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Not signed in',
          message: 'Log in to view your profile and saved addresses.',
        ),
      );
    }

    return Scaffold(
      appBar: const WashNowAppBar(title: 'My Profile'),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            BrandHero(
              key: const ValueKey('profile-hero'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                AppSpacing.xl,
                AppSpacing.base,
                AppSpacing.xl,
              ),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(32),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withAlpha(90)),
                    ),
                    child: Text(
                      user.firstName.isNotEmpty
                          ? user.firstName[0].toUpperCase()
                          : 'U',
                      style: AppTextStyles.display.copyWith(
                        color: Colors.white,
                        fontSize: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.base),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleLarge.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white.withAlpha(230),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.mobile,
                          style: AppTextStyles.label.copyWith(
                            color: Colors.white.withAlpha(200),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                AppSpacing.lg,
                AppSpacing.base,
                AppSpacing.base,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: 'Saved Addresses',
                    trailing: TextButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Address'),
                      onPressed: () => _showAddressBottomSheet(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  if (user.savedAddresses.isEmpty)
                    const AppCard(
                      padding: EdgeInsets.zero,
                      child: EmptyState(
                        icon: Icons.location_off_outlined,
                        title: 'No saved addresses yet',
                        message:
                            'Add an address in Tulunan for quick checkout.',
                      ),
                    )
                  else
                    ...user.savedAddresses.map((addr) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                            ),
                            leading: const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.cobalt,
                            ),
                            title: Text(
                              addr.displayShort,
                              style: AppTextStyles.bodyMedium,
                            ),
                            subtitle: Text(
                              addr.landmark.isNotEmpty
                                  ? 'Landmark: ${addr.landmark}'
                                  : addr.province,
                              style: AppTextStyles.label,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                  ),
                                  tooltip: 'Edit',
                                  onPressed: () =>
                                      _showAddressBottomSheet(addr),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                    color: AppColors.error,
                                  ),
                                  tooltip: 'Delete',
                                  onPressed: () => _confirmDeleteAddress(addr),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: AppSpacing.lg),

                  // Shop Information Card
                  AppCard(
                    backgroundColor: AppColors.cobaltTint,
                    borderColor: AppColors.cobalt.withAlpha(50),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DC Laundry Tulunan',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        const Text(
                          'Tulunan, Cotabato (North Cotabato), Philippines\nOpen: Monday to Saturday, 7:00 AM – 6:00 PM\nPhone: (0917) 123-4567',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  SecondaryButton(
                    icon: Icons.logout,
                    label: 'Log Out',
                    foregroundColor: AppColors.error,
                    onPressed: _handleLogout,
                  ),
                  const SizedBox(height: AppSpacing.base),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: _onNavigationItemTapped,
        destinations: const [
          NavigationDestination(
            icon: AppSvgIcon('nav_home', size: 22, color: AppColors.textMuted),
            selectedIcon: AppSvgIcon(
              'nav_home',
              size: 22,
              color: AppColors.cobalt,
            ),
            label: 'Home',
          ),
          NavigationDestination(
            icon: AppSvgIcon(
              'nav_orders',
              size: 22,
              color: AppColors.textMuted,
            ),
            selectedIcon: AppSvgIcon(
              'nav_orders',
              size: 22,
              color: AppColors.cobalt,
            ),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: AppSvgIcon(
              'nav_profile',
              size: 22,
              color: AppColors.textMuted,
            ),
            selectedIcon: AppSvgIcon(
              'nav_profile',
              size: 22,
              color: AppColors.cobalt,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _AddressFormSheet extends StatefulWidget {
  final Address? existingAddress;
  final ValueChanged<Address> onSave;

  const _AddressFormSheet({this.existingAddress, required this.onSave});

  @override
  State<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<_AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _streetController;
  late TextEditingController _landmarkController;

  List<PSGCItem> _provinces = [];
  List<PSGCItem> _municipalities = [];
  List<PSGCItem> _barangays = [];
  PSGCItem? _selectedProvince;
  PSGCItem? _selectedMunicipality;
  PSGCItem? _selectedBarangay;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _streetController = TextEditingController(
      text: widget.existingAddress?.street ?? '',
    );
    _landmarkController = TextEditingController(
      text: widget.existingAddress?.landmark ?? '',
    );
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
      _selectedProvince =
          provs
              .where(
                (p) =>
                    widget.existingAddress != null &&
                    widget.existingAddress!.province.contains(p.name),
              )
              .firstOrNull ??
          provs.where((p) => p.name.contains('Cotabato')).firstOrNull ??
          (provs.isNotEmpty ? provs.first : null);
    });

    if (_selectedProvince != null) {
      final muns = await PSGCService.getCitiesMunicipalities(
        _selectedProvince!.code,
      );
      if (!mounted) return;
      setState(() {
        _municipalities = muns;
        _selectedMunicipality =
            muns
                .where(
                  (m) =>
                      widget.existingAddress != null &&
                      widget.existingAddress!.municipality.toLowerCase() ==
                          m.name.toLowerCase(),
                )
                .firstOrNull ??
            muns.where((m) => m.name.toLowerCase() == 'tulunan').firstOrNull ??
            (muns.isNotEmpty ? muns.first : null);
      });

      if (_selectedMunicipality != null) {
        final brgys = await PSGCService.getBarangays(
          _selectedMunicipality!.code,
        );
        if (!mounted) return;
        setState(() {
          _barangays = brgys;
          _selectedBarangay =
              brgys
                  .where(
                    (b) =>
                        widget.existingAddress != null &&
                        widget.existingAddress!.barangay.toLowerCase() ==
                            b.name.toLowerCase(),
                  )
                  .firstOrNull ??
              (brgys.isNotEmpty ? brgys.first : null);
          _loading = false;
        });
      }
    }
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
      if (muns.isNotEmpty) {
        _onMunicipalityChanged(muns.first);
      }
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
      if (brgys.isNotEmpty) {
        _selectedBarangay = brgys.first;
      }
    });
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProvince == null ||
        _selectedMunicipality == null ||
        _selectedBarangay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Province, Municipality, and Barangay'),
        ),
      );
      return;
    }

    final address = Address(
      id: widget.existingAddress?.id ?? const Uuid().v4(),
      province: _selectedProvince!.name,
      municipality: _selectedMunicipality!.name,
      barangay: _selectedBarangay!.name,
      street: _streetController.text.trim(),
      landmark: _landmarkController.text.trim(),
    );

    widget.onSave(address);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.sheetTop,
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                widget.existingAddress == null
                    ? 'Add New Address'
                    : 'Edit Address',
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: AppSpacing.base),
              if (_loading)
                const LoadingSkeleton(
                  height: 160,
                  borderRadius: AppRadius.control,
                )
              else ...[
                DropdownButtonFormField<PSGCItem>(
                  isExpanded: true,
                  initialValue: _selectedProvince,
                  decoration: const InputDecoration(labelText: 'Province'),
                  items: _provinces
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(p.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: _onProvinceChanged,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<PSGCItem>(
                  isExpanded: true,
                  initialValue: _selectedMunicipality,
                  decoration: const InputDecoration(labelText: 'Municipality'),
                  items: _municipalities
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(m.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: _onMunicipalityChanged,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<PSGCItem>(
                  isExpanded: true,
                  initialValue: _selectedBarangay,
                  decoration: const InputDecoration(labelText: 'Barangay'),
                  items: _barangays
                      .map(
                        (b) => DropdownMenuItem(
                          value: b,
                          child: Text(b.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (b) => setState(() => _selectedBarangay = b),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _streetController,
                  decoration: const InputDecoration(
                    labelText: 'Street Name / House Number',
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Please enter street name'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _landmarkController,
                  decoration: const InputDecoration(
                    labelText: 'Landmark',
                    hintText: 'e.g. Near plaza or behind bakery',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(label: 'Save Address', onPressed: _handleSave),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
