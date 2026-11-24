import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/services/business_rules.dart';
import '../../data/services/psgc_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_draft_provider.dart';
import '../shared/washnow_app_bar.dart';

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
      // Default to today + 2 hours
      final now = DateTime.now().add(const Duration(hours: 2));
      _selectedDate = DateTime(now.year, now.month, now.day);
      _selectedTime = TimeOfDay(hour: now.hour, minute: now.minute);
      _updateScheduleTime();
    }

    // Default address from user
    if (draft.selectedAddress == null && user != null && user.savedAddresses.isNotEmpty) {
      draft.setAddress(user.savedAddresses.first);
    }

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
      if (cot != null) {
        _onProvinceChanged(cot);
      }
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
      final tulunan = muns.where((m) => m.name.toLowerCase() == 'tulunan').firstOrNull;
      if (tulunan != null) {
        _onMunicipalityChanged(tulunan);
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
    setState(() {
      _scheduleError = error;
    });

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
    if (_selectedProvince == null ||
        _selectedMunicipality == null ||
        _selectedBarangay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select province, municipality, and barangay')),
      );
      return;
    }
    if (_streetController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter street address')),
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
    final user = context.watch<AuthProvider>().currentUser;
    final savedAddresses = user?.savedAddresses ?? [];

    final isNextEnabled = draft.isStep2Valid && _scheduleError == null;

    return Scaffold(
      appBar: const WashNowAppBar(title: 'Pickup & Delivery (2 of 3)'),
      body: SafeArea(
        child: Column(
          children: [
            // Stepper indicator banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              color: Colors.white,
              child: Row(
                children: [
                  _buildStepIndicator(1, 'Service', true),
                  _buildStepLine(true),
                  _buildStepIndicator(2, 'Schedule', true),
                  _buildStepLine(false),
                  _buildStepIndicator(3, 'Payment', false),
                ],
              ),
            ),
            const Divider(height: 1),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pickup Method SegmentedButton
                    const Text(
                      'Pickup Method',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<PickupMethod>(
                      segments: const [
                        ButtonSegment(
                          value: PickupMethod.homePickup,
                          label: Text('Home Pickup (Free)'),
                          icon: Icon(Icons.home_outlined),
                        ),
                        ButtonSegment(
                          value: PickupMethod.dropOffAtShop,
                          label: Text('Drop-off at Shop'),
                          icon: Icon(Icons.store_outlined),
                        ),
                      ],
                      selected: {draft.pickupMethod},
                      onSelectionChanged: (newSet) {
                        draft.setPickupMethod(newSet.first);
                      },
                    ),
                    const SizedBox(height: 20),

                    // Return Method SegmentedButton
                    const Text(
                      'Return Method',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<ReturnMethod>(
                      segments: const [
                        ButtonSegment(
                          value: ReturnMethod.delivery,
                          label: Text('Delivery (+₱30)'),
                          icon: Icon(Icons.delivery_dining_outlined),
                        ),
                        ButtonSegment(
                          value: ReturnMethod.shopPickup,
                          label: Text('Pickup at Shop (₱0)'),
                          icon: Icon(Icons.storefront_outlined),
                        ),
                      ],
                      selected: {draft.returnMethod},
                      onSelectionChanged: (newSet) {
                        draft.setReturnMethod(newSet.first);
                      },
                    ),
                    const SizedBox(height: 24),

                    // Date & Time Picker
                    const Text(
                      'Schedule Date & Time',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Past dates and past times today are not selectable.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.calendar_month),
                            label: Text(
                              _selectedDate != null
                                  ? Formatters.date(_selectedDate!)
                                  : 'Select Date',
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _pickDate,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.access_time),
                            label: Text(
                              _selectedTime != null
                                  ? _selectedTime!.format(context)
                                  : 'Select Time',
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _pickTime,
                          ),
                        ),
                      ],
                    ),

                    // Schedule Inline Error
                    if (_scheduleError != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, size: 18, color: Colors.red),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _scheduleError!,
                                style: const TextStyle(color: Colors.red, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    // Address Section (Shown when pickupMethod == homePickup OR returnMethod == delivery)
                    if (draft.needsAddress) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Address in Tulunan',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          if (savedAddresses.isNotEmpty)
                            TextButton.icon(
                              icon: Icon(_isNewAddress ? Icons.list : Icons.add, size: 16),
                              label: Text(_isNewAddress ? 'Choose Saved' : 'Add New'),
                              onPressed: () {
                                setState(() => _isNewAddress = !_isNewAddress);
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (!_isNewAddress && savedAddresses.isNotEmpty) ...[
                        // Saved Addresses List
                        ...savedAddresses.map((addr) {
                          final isSelected = draft.selectedAddress?.id == addr.id;
                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isSelected
                                    ? WashNowTheme.primaryBlue
                                    : Colors.grey.shade200,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: ListTile(
                              leading: Icon(
                                Icons.location_on,
                                color: isSelected
                                    ? WashNowTheme.primaryBlue
                                    : Colors.grey,
                              ),
                              title: Text(
                                addr.displayShort,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: addr.landmark.isNotEmpty
                                  ? Text('Landmark: ${addr.landmark}')
                                  : null,
                              trailing: Radio<String>(
                                value: addr.id,
                                groupValue: draft.selectedAddress?.id,
                                onChanged: (_) => draft.setAddress(addr),
                              ),
                              onTap: () => draft.setAddress(addr),
                            ),
                          );
                        }),
                      ] else ...[
                        // New Address Form with PSGC
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Enter Address Details',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<PSGCItem>(
                                  isExpanded: true,
                                  value: _selectedProvince,
                                  decoration:
                                      const InputDecoration(labelText: 'Province'),
                                  items: _provinces
                                      .map((p) => DropdownMenuItem(
                                            value: p,
                                            child: Text(p.name,
                                                overflow: TextOverflow.ellipsis),
                                          ))
                                      .toList(),
                                  onChanged: _onProvinceChanged,
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<PSGCItem>(
                                  isExpanded: true,
                                  value: _selectedMunicipality,
                                  decoration: const InputDecoration(
                                      labelText: 'Municipality'),
                                  items: _municipalities
                                      .map((m) => DropdownMenuItem(
                                            value: m,
                                            child: Text(m.name,
                                                overflow: TextOverflow.ellipsis),
                                          ))
                                      .toList(),
                                  onChanged: _onMunicipalityChanged,
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<PSGCItem>(
                                  isExpanded: true,
                                  value: _selectedBarangay,
                                  decoration:
                                      const InputDecoration(labelText: 'Barangay'),
                                  items: _barangays
                                      .map((b) => DropdownMenuItem(
                                            value: b,
                                            child: Text(b.name,
                                                overflow: TextOverflow.ellipsis),
                                          ))
                                      .toList(),
                                  onChanged: (b) =>
                                      setState(() => _selectedBarangay = b),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _streetController,
                                  decoration: const InputDecoration(
                                      labelText: 'Street / House No.'),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _landmarkController,
                                  decoration:
                                      const InputDecoration(labelText: 'Landmark'),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _saveNewAddressAndSelect,
                                  child: const Text('Save and Use Address'),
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

            // Bottom Bar with Summary & Next
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(15),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimated Total (Delivery: ${Formatters.peso(draft.deliveryFee)})',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            Formatters.peso(draft.total),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: WashNowTheme.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: isNextEnabled
                          ? () {
                              Navigator.of(context)
                                  .pushNamed(Routes.checkoutPayment);
                            }
                          : null,
                      child: const Row(
                        children: [
                          Text('Next'),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 18),
                        ],
                      ),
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

  Widget _buildStepIndicator(int step, String label, bool active) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor:
              active ? WashNowTheme.primaryBlue : Colors.grey.shade300,
          child: Text(
            '$step',
            style: TextStyle(
              fontSize: 12,
              color: active ? Colors.white : Colors.grey.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
            color: active ? WashNowTheme.primaryBlue : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool done) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: done ? WashNowTheme.primaryBlue : Colors.grey.shade300,
      ),
    );
  }
}
