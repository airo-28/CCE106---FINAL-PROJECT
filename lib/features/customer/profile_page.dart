import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/services/psgc_service.dart';
import '../../providers/auth_provider.dart';
import '../shared/washnow_app_bar.dart';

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
        content: Text('Are you sure you want to remove "${address.displayShort}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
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

  void _handleLogout() async {
    final auth = context.read<AuthProvider>();
    await auth.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User not signed in')),
      );
    }

    return Scaffold(
      appBar: const WashNowAppBar(title: 'My Profile'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            // User Avatar & Name Card
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: WashNowTheme.primaryBlue.withAlpha(30),
                      child: Text(
                        user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: WashNowTheme.primaryBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            style: const TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.mobile,
                            style: const TextStyle(fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Saved Addresses Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Saved Addresses',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Address'),
                  onPressed: () => _showAddressBottomSheet(),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Addresses List
            if (user.savedAddresses.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(Icons.location_off_outlined,
                            size: 40, color: Colors.grey),
                        const SizedBox(height: 8),
                        const Text(
                          'No saved addresses yet',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Add an address in Tulunan for quick checkout.',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...user.savedAddresses.map((addr) {
                return Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.location_on,
                      color: WashNowTheme.primaryBlue,
                    ),
                    title: Text(
                      addr.displayShort,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: addr.landmark.isNotEmpty
                      ? Text('Landmark: ${addr.landmark}')
                      : Text(addr.province),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          tooltip: 'Edit',
                          onPressed: () => _showAddressBottomSheet(addr),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              size: 20, color: Colors.red),
                          tooltip: 'Delete',
                          onPressed: () => _confirmDeleteAddress(addr),
                        ),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 24),

            // Shop Information Card
            Card(
              elevation: 0,
              color: Colors.blue.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.blue.shade100),
              ),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DC Laundry Tulunan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: WashNowTheme.primaryBlue,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tulunan, Cotabato (North Cotabato), Philippines\nOpen: Monday to Saturday, 7:00 AM – 6:00 PM\nPhone: (0917) 123-4567',
                      style: TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Logout Button
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Log Out', style: TextStyle(fontSize: 16)),
              onPressed: _handleLogout,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: _onNavigationItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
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
    _streetController =
        TextEditingController(text: widget.existingAddress?.street ?? '');
    _landmarkController =
        TextEditingController(text: widget.existingAddress?.landmark ?? '');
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
      _selectedProvince = provs
              .where((p) =>
                  widget.existingAddress != null &&
                  widget.existingAddress!.province.contains(p.name))
              .firstOrNull ??
          provs.where((p) => p.name.contains('Cotabato')).firstOrNull ??
          (provs.isNotEmpty ? provs.first : null);
    });

    if (_selectedProvince != null) {
      final muns = await PSGCService.getCitiesMunicipalities(_selectedProvince!.code);
      if (!mounted) return;
      setState(() {
        _municipalities = muns;
        _selectedMunicipality = muns
                .where((m) =>
                    widget.existingAddress != null &&
                    widget.existingAddress!.municipality.toLowerCase() ==
                        m.name.toLowerCase())
                .firstOrNull ??
            muns.where((m) => m.name.toLowerCase() == 'tulunan').firstOrNull ??
            (muns.isNotEmpty ? muns.first : null);
      });

      if (_selectedMunicipality != null) {
        final brgys = await PSGCService.getBarangays(_selectedMunicipality!.code);
        if (!mounted) return;
        setState(() {
          _barangays = brgys;
          _selectedBarangay = brgys
                  .where((b) =>
                      widget.existingAddress != null &&
                      widget.existingAddress!.barangay.toLowerCase() ==
                          b.name.toLowerCase())
                  .firstOrNull ??
              (brgys.isNotEmpty ? brgys.first : null);
          _loading = false;
        });
      }
    }
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProvince == null ||
        _selectedMunicipality == null ||
        _selectedBarangay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Province, Municipality, and Barangay')),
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
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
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
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.existingAddress == null ? 'Add New Address' : 'Edit Address',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else ...[
                DropdownButtonFormField<PSGCItem>(
                  isExpanded: true,
                  value: _selectedProvince,
                  decoration: const InputDecoration(labelText: 'Province'),
                  items: _provinces
                      .map((p) => DropdownMenuItem(
                            value: p,
                            child: Text(p.name, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (p) => setState(() => _selectedProvince = p),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<PSGCItem>(
                  isExpanded: true,
                  value: _selectedMunicipality,
                  decoration: const InputDecoration(labelText: 'Municipality'),
                  items: _municipalities
                      .map((m) => DropdownMenuItem(
                            value: m,
                            child: Text(m.name, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (m) => setState(() => _selectedMunicipality = m),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<PSGCItem>(
                  isExpanded: true,
                  value: _selectedBarangay,
                  decoration: const InputDecoration(labelText: 'Barangay'),
                  items: _barangays
                      .map((b) => DropdownMenuItem(
                            value: b,
                            child: Text(b.name, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (b) => setState(() => _selectedBarangay = b),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _streetController,
                  decoration: const InputDecoration(
                    labelText: 'Street Name / House Number',
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Please enter street name'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _landmarkController,
                  decoration: const InputDecoration(
                    labelText: 'Landmark',
                    hintText: 'e.g. Near plaza or behind bakery',
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _handleSave,
                  child: const Text('Save Address'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
