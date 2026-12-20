import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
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
    final service = services.where((s) => s.id == widget.serviceId).firstOrNull;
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
      padding: EdgeInsets.zero,
      children: [
        BrandHero(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: AppRadius.controlAll,
                  border: Border.all(color: Colors.white.withAlpha(64)),
                ),
                alignment: Alignment.center,
                child: AppSvgIcon(
                  AppSvgIcon.forService(service.iconKey),
                  size: 24,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Service Usage Setup',
                      style: AppTextStyles.label.copyWith(
                        color: Colors.white.withAlpha(215),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      service.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${Formatters.peso(service.rate)} / ${service.unitLabel}',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white.withAlpha(225),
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
            AppSpacing.base,
            AppSpacing.base,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: AppColors.cobaltTint,
                            borderRadius: AppRadius.controlAll,
                          ),
                          child: const Icon(
                            Icons.calculate_outlined,
                            size: 18,
                            color: AppColors.cobalt,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Expanded(
                          child: Text(
                            'Supply Cost Estimate',
                            style: AppTextStyles.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Est. Supply Cost (1 ${service.unitLabel} order)',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              hasAnyCost ? Formatters.peso(estCost) : 'Not set',
                              style: AppTextStyles.figureLarge.copyWith(
                                color: AppColors.cobalt,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'Computed from linked supplies and current unit costs.',
                      style: AppTextStyles.label,
                    ),
                    const LaundryTicketDivider(verticalPadding: AppSpacing.md),
                    Row(
                      children: [
                        const Icon(
                          Icons.science_outlined,
                          size: 16,
                          color: AppColors.cobalt,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            _consumables!.isEmpty
                                ? 'No supplies linked yet'
                                : '${_consumables!.length} linked suppl${_consumables!.length == 1 ? 'y' : 'ies'}',
                            style: AppTextStyles.label.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Supplies Used',
                subtitle: 'Deducted from inventory when washing starts',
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
                  svgIcon: 'empty_inventory',
                  title: 'No inventory items yet',
                  message:
                      'Add items in Inventory first before linking them here.',
                )
              else if (_consumables!.isEmpty)
                const EmptyState(
                  icon: Icons.science_outlined,
                  title: 'No consumables linked',
                  message: 'Services without linked supplies will not deduct stock when washing starts.',
                )
              else
                ...List.generate(_consumables!.length, (index) {
                  final c = _consumables![index];
                  final item = itemsById[c.itemId];
                  final unitLabel = item?.unit.label ?? '';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: StaggeredEntrance(
                      index: index,
                      child: _ConsumableCard(
                        itemName: item?.name ?? 'Unknown item',
                        category: item?.category ?? InventoryCategory.other,
                        detail:
                            '${c.quantity.toStringAsFixed(1)} $unitLabel • ${c.basis.label}',
                        onRemove: () {
                          setState(() => _consumables!.removeAt(index));
                        },
                      ),
                    ),
                  );
                }),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: _isSaving ? 'Saving...' : 'Save Usage Setup',
                icon: Icons.save_outlined,
                onPressed: _isSaving ? null : () => _save(service),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConsumableCard extends StatelessWidget {
  final String itemName;
  final InventoryCategory category;
  final String detail;
  final VoidCallback onRemove;

  const _ConsumableCard({
    required this.itemName,
    required this.category,
    required this.detail,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base + AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.cobaltTint,
                    borderRadius: AppRadius.controlAll,
                  ),
                  alignment: Alignment.center,
                  child: AppSvgIcon(
                    AppSvgIcon.forInventoryCategory(category),
                    size: 20,
                    color: AppColors.cobalt,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        itemName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(detail, style: AppTextStyles.caption),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  tooltip: 'Remove supply',
                  onPressed: onRemove,
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: AppSpacing.xs,
              decoration: const BoxDecoration(
                color: AppColors.cobalt,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(AppRadius.card),
                ),
              ),
            ),
          ),
        ],
      ),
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
      ServiceConsumable(itemId: _selectedItem.id, quantity: qty, basis: _basis),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.xl,
      ),
      titlePadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.base,
        AppSpacing.lg,
        AppSpacing.base,
      ),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.cobaltTint,
              borderRadius: AppRadius.controlAll,
            ),
            child: const Icon(
              Icons.science_outlined,
              size: 19,
              color: AppColors.cobalt,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(
            child: Text('Add Supply Usage', style: AppTextStyles.titleMedium),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<InventoryItem>(
                isExpanded: true,
                initialValue: _selectedItem,
                decoration: const InputDecoration(
                  labelText: 'Supply Item',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                items: widget.items
                    .map(
                      (i) => DropdownMenuItem(
                        value: i,
                        child: Text(
                          '${i.name} (${i.unit.label})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Quantity (${_selectedItem.unit.label})',
                  prefixIcon: const Icon(Icons.straighten_outlined),
                ),
                validator: (v) => Validators.positiveNumber(v, 'Quantity'),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<ConsumableBasis>(
                isExpanded: true,
                initialValue: _basis,
                decoration: const InputDecoration(
                  labelText: 'Usage Basis',
                  prefixIcon: Icon(Icons.tune_outlined),
                ),
                items: ConsumableBasis.values
                    .map(
                      (b) => DropdownMenuItem(
                        value: b,
                        child: Text(
                          b.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _basis = v);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        PrimaryButton(label: 'Add', isFullWidth: false, onPressed: _submit),
      ],
    );
  }
}
