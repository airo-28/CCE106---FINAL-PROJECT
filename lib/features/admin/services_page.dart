import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../providers/admin_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/shared.dart';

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
    final nameController = TextEditingController(text: existing?.name ?? '');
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
            title: Text(
              existing == null ? 'Add Service' : 'Edit Service',
              style: AppTextStyles.titleMedium,
            ),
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
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: descController,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                      validator: (v) => Validators.required(v, 'Description'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: rateController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Rate (₱)',
                              prefixText: '₱',
                            ),
                            validator: (v) =>
                                Validators.positiveNumber(v, 'Rate'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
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
              PrimaryButton(
                label: 'Save',
                isFullWidth: false,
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
        title: const Text('Archive Service', style: AppTextStyles.titleMedium),
        content: Text(
          'Archive "${service.name}"? It will no longer appear on customer booking, but stays visible in past orders.',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          PrimaryButton(
            label: 'Archive',
            backgroundColor: AppColors.error,
            isFullWidth: false,
            onPressed: () async {
              await context.read<AdminProvider>().archiveService(service.id);
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
            },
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
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final servicesProv = context.watch<ServicesProvider>();
    final services = servicesProv.services;

    return Scaffold(
      body: ListView(
        padding: AppSpacing.page,
        children: [
          // Delivery Fee Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.delivery_dining_outlined,
                      color: AppColors.cobalt,
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Text(
                      'Delivery Fee Configuration',
                      style: AppTextStyles.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Applies only when the customer selects "Delivery" return method. Home pickup remains free.',
                  style: AppTextStyles.label,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _feeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Standard Delivery Fee (₱)',
                          prefixText: '₱ ',
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    PrimaryButton(
                      label: 'Update',
                      isFullWidth: false,
                      onPressed: _updateDeliveryFee,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Services Header
          SectionHeader(
            title: 'Laundry Services Catalog',
            trailing: PrimaryButton(
              label: 'Add Service',
              icon: Icons.add,
              isFullWidth: false,
              onPressed: () => _showAddEditServiceDialog(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          if (servicesProv.isLoading)
            const SkeletonCardList(itemCount: 3, padding: EdgeInsets.zero)
          else if (services.isEmpty)
            const EmptyState(
              icon: Icons.local_laundry_service_outlined,
              title: 'No services configured',
              message: 'Add a laundry service to make it available to customers.',
            )
          else
            ...services.map((svc) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AppCard(
                  backgroundColor: svc.isActive
                      ? AppColors.surface
                      : AppColors.surfaceRaised,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    svc.name,
                                    style: AppTextStyles.titleMedium.copyWith(
                                      color: svc.isActive
                                          ? AppColors.textPrimary
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                                if (!svc.isActive) ...[
                                  const SizedBox(width: AppSpacing.sm),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.border,
                                      borderRadius: AppRadius.tagAll,
                                    ),
                                    child: const Text(
                                      'Archived',
                                      style: AppTextStyles.label,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Switch(
                            value: svc.isActive,
                            activeThumbColor: AppColors.cobalt,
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
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        svc.description,
                        style: AppTextStyles.caption.copyWith(
                          color: svc.isActive
                              ? AppColors.textSecondary
                              : AppColors.textMuted,
                        ),
                      ),
                      const LaundryTicketDivider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${Formatters.peso(svc.rate)} / ${svc.unitLabel}',
                            style: AppTextStyles.figure.copyWith(
                              color: svc.isActive
                                  ? AppColors.cobalt
                                  : AppColors.textMuted,
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                tooltip: 'Edit Service',
                                onPressed: () =>
                                    _showAddEditServiceDialog(svc),
                              ),
                              if (svc.isActive)
                                IconButton(
                                  icon: const Icon(
                                    Icons.archive_outlined,
                                    size: 20,
                                    color: AppColors.warning,
                                  ),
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
