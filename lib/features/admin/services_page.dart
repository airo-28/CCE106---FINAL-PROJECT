import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../providers/admin_provider.dart';
import '../../providers/services_provider.dart';

class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  final _feeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final fee = context.read<ServicesProvider>().deliveryFee;
    _feeController.text = fee.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _feeController.dispose();
    super.dispose();
  }

  void _showAddEditServiceDialog([LaundryService? existing]) {
    final formKey = GlobalKey<FormState>();
    final nameController =
        TextEditingController(text: existing?.name ?? '');
    final descController =
        TextEditingController(text: existing?.description ?? '');
    final rateController =
        TextEditingController(text: existing?.rate.toStringAsFixed(2) ?? '');
    ServiceUnit unit = existing?.unit ?? ServiceUnit.kg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text(existing == null ? 'Add Service' : 'Edit Service'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration:
                          const InputDecoration(labelText: 'Service Name'),
                      validator: (v) => Validators.required(v, 'Service name'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descController,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                      validator: (v) => Validators.required(v, 'Description'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: rateController,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Rate (₱)',
                              prefixText: '₱',
                            ),
                            validator: (v) =>
                                Validators.positiveNumber(v, 'Rate'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<ServiceUnit>(
                            isExpanded: true,
                            initialValue: unit,
                            decoration:
                                const InputDecoration(labelText: 'Unit'),
                            items: const [
                              DropdownMenuItem(
                                value: ServiceUnit.kg,
                                child: Text('per Kilogram (kg)'),
                              ),
                              DropdownMenuItem(
                                value: ServiceUnit.piece,
                                child: Text('per Piece (pc)'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) setDialogState(() => unit = val);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final rate = double.parse(rateController.text);
                  final admin = context.read<AdminProvider>();

                  if (existing == null) {
                    final newService = LaundryService(
                      id: const Uuid().v4(),
                      name: nameController.text.trim(),
                      description: descController.text.trim(),
                      rate: rate,
                      unit: unit,
                      iconKey: unit == ServiceUnit.piece
                          ? 'dry_cleaning'
                          : 'local_laundry_service',
                      isActive: true,
                    );
                    await admin.addService(newService);
                  } else {
                    final updated = existing.copyWith(
                      name: nameController.text.trim(),
                      description: descController.text.trim(),
                      rate: rate,
                      unit: unit,
                    );
                    await admin.updateService(updated);
                  }

                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmArchive(LaundryService service) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive Service'),
        content: Text(
          'Archive "${service.name}"? It will no longer appear on customer booking, but will remain visible in existing and past orders.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await context.read<AdminProvider>().archiveService(service.id);
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
            },
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateDeliveryFee() async {
    final parsed = double.tryParse(_feeController.text);
    if (parsed == null || parsed < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid delivery fee')),
      );
      return;
    }

    final admin = context.read<AdminProvider>();
    final services = context.read<ServicesProvider>();
    await admin.updateDeliveryFee(parsed);
    await services.updateDeliveryFee(parsed);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Delivery fee updated to ${Formatters.peso(parsed)}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = context.watch<ServicesProvider>().services;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Delivery Fee Settings Card
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.delivery_dining,
                          color: WashNowTheme.primaryBlue),
                      SizedBox(width: 8),
                      Text(
                        'Delivery Fee Configuration',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Applies only when the customer selects "Delivery" return method. Home pickup remains free.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _feeController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Standard Delivery Fee (₱)',
                            prefixText: '₱ ',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _updateDeliveryFee,
                        child: const Text('Update'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Services Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Laundry Services Catalog',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Service'),
                onPressed: () => _showAddEditServiceDialog(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Services List
          ...services.map((svc) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: svc.isActive
                      ? Colors.transparent
                      : Colors.grey.shade300,
                ),
              ),
              color: svc.isActive ? Colors.white : Colors.grey.shade100,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              svc.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: svc.isActive
                                    ? Colors.black87
                                    : Colors.grey,
                              ),
                            ),
                            if (!svc.isActive) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Archived',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        // Active Switch
                        Switch(
                          value: svc.isActive,
                          activeColor: WashNowTheme.primaryBlue,
                          onChanged: (val) {
                            if (!val) {
                              _confirmArchive(svc);
                            } else {
                              context.read<AdminProvider>().updateService(
                                    svc.copyWith(isActive: true),
                                  );
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      svc.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: svc.isActive ? Colors.grey.shade700 : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${Formatters.peso(svc.rate)} / ${svc.unitLabel}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: svc.isActive
                                ? WashNowTheme.primaryBlue
                                : Colors.grey,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              tooltip: 'Edit Service',
                              onPressed: () => _showAddEditServiceDialog(svc),
                            ),
                            if (svc.isActive)
                              IconButton(
                                icon: const Icon(Icons.archive_outlined,
                                    size: 20, color: Colors.orange),
                                tooltip: 'Archive Service',
                                onPressed: () => _confirmArchive(svc),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
