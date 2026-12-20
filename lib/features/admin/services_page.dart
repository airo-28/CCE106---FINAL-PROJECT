import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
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
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.xl,
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.warningSurface,
                borderRadius: AppRadius.controlAll,
              ),
              child: const Icon(
                Icons.archive_outlined,
                size: 19,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(
              child: Text('Archive Service', style: AppTextStyles.titleMedium),
            ),
          ],
        ),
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
    final activeCount = services.where((s) => s.isActive).length;

    return Scaffold(
      body: ListView(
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
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(30),
                    borderRadius: AppRadius.controlAll,
                    border: Border.all(color: Colors.white.withAlpha(64)),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.local_laundry_service_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Service Catalog',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: Colors.white,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Manage laundry rates, supplies, and delivery fee',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          color: Colors.white.withAlpha(215),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!servicesProv.isLoading) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(30),
                      borderRadius: AppRadius.tagAll,
                      border: Border.all(color: Colors.white.withAlpha(70)),
                    ),
                    child: Text(
                      '$activeCount active',
                      style: AppTextStyles.label.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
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
                // Delivery Fee Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.cobaltTint,
                              borderRadius: AppRadius.controlAll,
                            ),
                            child: const Icon(
                              Icons.delivery_dining_outlined,
                              size: 19,
                              color: AppColors.cobalt,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Text(
                              'Delivery Fee Configuration',
                              style: AppTextStyles.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                        'Applies only when the customer selects "Delivery" return method. Home pickup remains free.',
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final stacked = constraints.maxWidth < 380;
                          final field = Form(
                            key: _feeFormKey,
                            child: TextFormField(
                              controller: _feeController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Standard Delivery Fee (₱)',
                                prefixIcon: Icon(Icons.payments_outlined),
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
                          );
                          final button = PrimaryButton(
                            label: 'Update',
                            icon: Icons.save_outlined,
                            isFullWidth: stacked,
                            onPressed: _updateDeliveryFee,
                          );
                          if (stacked) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                field,
                                const SizedBox(height: AppSpacing.md),
                                button,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: field),
                              const SizedBox(width: AppSpacing.md),
                              button,
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Services Header
                SectionHeader(
                  title: 'Laundry Services Catalog',
                  subtitle:
                      '${services.length} configured • $activeCount active',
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
                    message:
                        'Add your first laundry service so customers can book.',
                    actionLabel: 'Add your first service',
                    onAction: () => _showAddEditServiceDialog(),
                  )
                else
                  ...List.generate(services.length, (index) {
                    final svc = services[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: StaggeredEntrance(
                        index: index,
                        child: _ServiceCard(
                          service: svc,
                          onToggleActive: (val) {
                            if (!val) {
                              _confirmArchive(svc);
                            } else {
                              context.read<AdminProvider>().updateService(
                                svc.copyWith(isActive: true),
                              );
                            }
                          },
                          onEdit: () => _showAddEditServiceDialog(svc),
                          onArchive: svc.isActive
                              ? () => _confirmArchive(svc)
                              : null,
                          onSupplies: () {
                            Navigator.of(context).pushNamed(
                              Routes.adminServiceUsage,
                              arguments: svc.id,
                            );
                          },
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final LaundryService service;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onEdit;
  final VoidCallback? onArchive;
  final VoidCallback onSupplies;

  const _ServiceCard({
    required this.service,
    required this.onToggleActive,
    required this.onEdit,
    required this.onArchive,
    required this.onSupplies,
  });

  @override
  Widget build(BuildContext context) {
    final active = service.isActive;
    final nameColor = active ? AppColors.textPrimary : AppColors.textMuted;
    final iconColor = active ? AppColors.cobalt : AppColors.textMuted;
    final iconSurface = active ? AppColors.cobaltTint : AppColors.surfaceRaised;

    return AppCard(
      padding: EdgeInsets.zero,
      backgroundColor: active ? null : AppColors.surfaceRaised,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base + AppSpacing.xs,
              AppSpacing.base,
              AppSpacing.base,
              AppSpacing.base,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: iconSurface,
                        borderRadius: AppRadius.controlAll,
                      ),
                      alignment: Alignment.center,
                      child: AppSvgIcon(
                        AppSvgIcon.forService(service.iconKey),
                        size: 22,
                        color: iconColor,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  service.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleMedium.copyWith(
                                    color: nameColor,
                                  ),
                                ),
                              ),
                              if (!active) ...[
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
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            service.description,
                            style: AppTextStyles.caption.copyWith(
                              color: active
                                  ? AppColors.textSecondary
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Switch(
                      value: service.isActive,
                      activeThumbColor: AppColors.cobalt,
                      onChanged: onToggleActive,
                    ),
                  ],
                ),
                const LaundryTicketDivider(verticalPadding: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${Formatters.peso(service.rate)} / ${service.unitLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.figure.copyWith(
                          color: active
                              ? AppColors.cobalt
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.end,
                    children: [
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.science_outlined, size: 17),
                        label: Text(
                          service.consumables.isEmpty
                              ? 'Supplies'
                              : 'Supplies (${service.consumables.length})',
                        ),
                        onPressed: onSupplies,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: 'Edit Service',
                        onPressed: onEdit,
                      ),
                      if (onArchive != null)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(
                            Icons.archive_outlined,
                            size: 20,
                            color: AppColors.warning,
                          ),
                          tooltip: 'Archive Service',
                          onPressed: onArchive,
                        ),
                    ],
                  ),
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
              decoration: BoxDecoration(
                color: active ? AppColors.cobalt : AppColors.textMuted,
                borderRadius: const BorderRadius.horizontal(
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
    _descController = TextEditingController(
      text: widget.existing?.description ?? '',
    );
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
              Icons.local_laundry_service_outlined,
              size: 19,
              color: AppColors.cobalt,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              widget.existing == null ? 'Add Service' : 'Edit Service',
              style: AppTextStyles.titleMedium,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Service Name',
                  prefixIcon: Icon(Icons.local_laundry_service_outlined),
                ),
                validator: (v) => Validators.required(v, 'Service name'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                validator: (v) => Validators.required(v, 'Description'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _rateController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Rate (₱)',
                  prefixText: '₱',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (v) => Validators.positiveNumber(v, 'Rate'),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<ServiceUnit>(
                isExpanded: true,
                initialValue: _unit,
                decoration: const InputDecoration(
                  labelText: 'Unit',
                  prefixIcon: Icon(Icons.straighten_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: ServiceUnit.kg,
                    child: Text(
                      'per Kilogram (kg)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: ServiceUnit.piece,
                    child: Text(
                      'per Piece (pc)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _unit = val);
                },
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
