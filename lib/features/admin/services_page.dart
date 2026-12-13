import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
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
  final _feeFormKey = GlobalKey<FormState>();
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
    showDialog(
      context: context,
      builder: (_) => _ServiceFormDialog(existing: existing),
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
    if (!(_feeFormKey.currentState?.validate() ?? false)) return;
    final parsed = double.tryParse(_feeController.text);
    if (parsed == null || parsed < 0) return;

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
                      child: Form(
                        key: _feeFormKey,
                        child: TextFormField(
                          controller: _feeController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Standard Delivery Fee (₱)',
                            prefixText: '₱ ',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Delivery fee is required';
                            }
                            final numVal = double.tryParse(v.trim());
                            if (numVal == null || numVal < 0) {
                              return 'Enter 0 or a positive amount';
                            }
                            return null;
                          },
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
          else if (servicesProv.errorMessage != null)
            EmptyState(
              isError: true,
              icon: Icons.error_outline,
              title: 'Unable to load services',
              message: servicesProv.errorMessage!,
            )
          else if (services.isEmpty)
            EmptyState(
              icon: Icons.local_laundry_service_outlined,
              svgIcon: 'empty_orders',
              title: 'No services configured yet',
              message: 'Add your first laundry service so customers can book.',
              actionLabel: 'Add your first service',
              onAction: () => _showAddEditServiceDialog(),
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
                              TextButton.icon(
                                icon: const Icon(Icons.science_outlined, size: 18),
                                label: Text(
                                  svc.consumables.isEmpty
                                      ? 'Supplies'
                                      : 'Supplies (${svc.consumables.length})',
                                ),
                                onPressed: () {
                                  Navigator.of(context).pushNamed(
                                    Routes.adminServiceUsage,
                                    arguments: svc.id,
                                  );
                                },
                              ),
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

class _ServiceFormDialog extends StatefulWidget {
  final LaundryService? existing;

  const _ServiceFormDialog({this.existing});

  @override
  State<_ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<_ServiceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _rateController;
  late ServiceUnit _unit;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descController =
        TextEditingController(text: widget.existing?.description ?? '');
    _rateController = TextEditingController(
      text: widget.existing?.rate.toStringAsFixed(2) ?? '',
    );
    _unit = widget.existing?.unit ?? ServiceUnit.kg;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    try {
      final rate = double.parse(_rateController.text);
      final admin = context.read<AdminProvider>();

      if (widget.existing == null) {
        final newService = LaundryService(
          id: const Uuid().v4(),
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          rate: rate,
          unit: _unit,
          iconKey: _unit == ServiceUnit.piece
              ? 'dry_cleaning'
              : 'local_laundry_service',
          isActive: true,
        );
        await admin.addService(newService);
      } else {
        final updated = widget.existing!.copyWith(
          name: _nameController.text.trim(),
          description: _descController.text.trim(),
          rate: rate,
          unit: _unit,
        );
        await admin.updateService(updated);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.existing == null ? 'Add Service' : 'Edit Service',
        style: AppTextStyles.titleMedium,
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Service Name'),
                validator: (v) => Validators.required(v, 'Service name'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) => Validators.required(v, 'Description'),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _rateController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Rate (₱)',
                        prefixText: '₱',
                      ),
                      validator: (v) => Validators.positiveNumber(v, 'Rate'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: DropdownButtonFormField<ServiceUnit>(
                      isExpanded: true,
                      initialValue: _unit,
                      decoration: const InputDecoration(labelText: 'Unit'),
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
                        if (val != null) setState(() => _unit = val);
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
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        PrimaryButton(
          label: 'Save',
          isFullWidth: false,
          isLoading: _isSubmitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}
