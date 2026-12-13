import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/services/inventory_rules.dart';
import '../../providers/admin_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/shared.dart';

class ServiceUsageSetupPage extends StatefulWidget {
  final String serviceId;

  const ServiceUsageSetupPage({super.key, required this.serviceId});

  @override
  State<ServiceUsageSetupPage> createState() => _ServiceUsageSetupPageState();
}

class _ServiceUsageSetupPageState extends State<ServiceUsageSetupPage> {
  List<ServiceConsumable>? _consumables;
  bool _isSaving = false;

  Future<void> _showAddConsumableDialog(List<InventoryItem> items) async {
    final added = await showDialog<ServiceConsumable>(
      context: context,
      builder: (_) => _AddConsumableDialog(items: items),
    );
    if (added != null && mounted) {
      setState(() {
        _consumables = [...?_consumables, added];
      });
    }
  }

  Future<void> _save(LaundryService service) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await context.read<AdminProvider>().updateService(
            service.copyWith(consumables: _consumables ?? service.consumables),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service supply usage saved')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $e'),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = context.watch<ServicesProvider>().services;
    final service =
        services.where((s) => s.id == widget.serviceId).firstOrNull;
    final inv = context.watch<InventoryProvider>();

    if (service == null) {
      return const EmptyState(
        icon: Icons.local_laundry_service_outlined,
        title: 'Service not found',
        message: 'Return to Services and select a valid service.',
      );
    }

    _consumables ??= List<ServiceConsumable>.from(service.consumables);
    final itemsById = inv.itemsById;
    final estCost = InventoryRules.estimatedSupplyCost(
      consumables: _consumables!,
      itemsById: itemsById,
      effectiveQuantity: 1.0,
    );
    final hasAnyCost = _consumables!.any(
      (c) => (itemsById[c.itemId]?.unitCost ?? 0) > 0,
    );

    return ListView(
      padding: AppSpacing.page,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(service.name, style: AppTextStyles.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${Formatters.peso(service.rate)} / ${service.unitLabel}',
                style: AppTextStyles.caption,
              ),
              const LaundryTicketDivider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Est. Supply Cost (1 ${service.unitLabel} order)',
                    style: AppTextStyles.bodyMedium,
                  ),
                  Text(
                    hasAnyCost ? Formatters.peso(estCost) : 'Not set',
                    style: AppTextStyles.figure.copyWith(
                      color: AppColors.cobalt,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(
          title: 'Supplies Used',
          trailing: PrimaryButton(
            label: 'Add Supply',
            icon: Icons.add,
            isFullWidth: false,
            onPressed: inv.activeItems.isEmpty
                ? null
                : () => _showAddConsumableDialog(inv.activeItems),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (inv.activeItems.isEmpty)
          const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'No inventory items yet',
            message: 'Add items in Inventory first before linking them here.',
          )
        else if (_consumables!.isEmpty)
          const EmptyState(
            icon: Icons.science_outlined,
            title: 'No consumables linked',
            message:
                'Services without linked supplies will not deduct stock when washing starts.',
          )
        else
          ...List.generate(_consumables!.length, (index) {
            final c = _consumables![index];
            final item = itemsById[c.itemId];
            final unitLabel = item?.unit.label ?? '';
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item?.name ?? 'Unknown item',
                            style: AppTextStyles.bodyMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${c.quantity.toStringAsFixed(1)} $unitLabel • ${c.basis.label}',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      tooltip: 'Remove supply',
                      onPressed: () {
                        setState(() => _consumables!.removeAt(index));
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: _isSaving ? 'Saving...' : 'Save Usage Setup',
          onPressed: _isSaving ? null : () => _save(service),
        ),
      ],
    );
  }
}

class _AddConsumableDialog extends StatefulWidget {
  final List<InventoryItem> items;

  const _AddConsumableDialog({required this.items});

  @override
  State<_AddConsumableDialog> createState() => _AddConsumableDialogState();
}

class _AddConsumableDialogState extends State<_AddConsumableDialog> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  late InventoryItem _selectedItem;
  ConsumableBasis _basis = ConsumableBasis.perServiceUnit;

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.items.first;
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final qty = double.parse(_qtyController.text.trim());
    Navigator.of(context).pop(
      ServiceConsumable(
        itemId: _selectedItem.id,
        quantity: qty,
        basis: _basis,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Supply Usage'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<InventoryItem>(
              initialValue: _selectedItem,
              decoration: const InputDecoration(labelText: 'Supply Item'),
              items: widget.items
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text('${i.name} (${i.unit.label})'),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedItem = v);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _qtyController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Quantity (${_selectedItem.unit.label})',
              ),
              validator: (v) => Validators.positiveNumber(v, 'Quantity'),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<ConsumableBasis>(
              initialValue: _basis,
              decoration: const InputDecoration(labelText: 'Usage Basis'),
              items: ConsumableBasis.values
                  .map((b) => DropdownMenuItem(value: b, child: Text(b.label)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _basis = v);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
