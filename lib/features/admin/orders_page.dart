import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../providers/admin_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/shared.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddWalkInDialog() {
    final services = context.read<ServicesProvider>().activeServices;
    if (services.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active services available')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => _WalkInOrderDialog(services: services),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final orders = admin.ordersListFiltered;

    return Scaffold(
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.md,
              AppSpacing.base,
              AppSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by order #, customer, or phone',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              admin.setOrdersSearchQuery('');
                            },
                          )
                        : null,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  ),
                  onChanged: admin.setOrdersSearchQuery,
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: admin.statusFilter == null,
                        onSelected: (val) {
                          if (val) admin.setStatusFilter(null);
                        },
                      ),
                      ...OrderStatus.values.map((status) {
                        final selected = admin.statusFilter == status;
                        final statusColor = StatusChip.getStatusColor(status);
                        return ChoiceChip(
                          key: ValueKey('admin-status-filter-${status.name}'),
                          avatar: AppSvgIcon(
                            AppSvgIcon.forStatus(status),
                            size: 16,
                            color: statusColor,
                          ),
                          label: Text(status.label),
                          labelStyle: AppTextStyles.label.copyWith(
                            color: selected
                                ? StatusChip.getStatusTextColor(status)
                                : AppColors.textSecondary,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                          selected: selected,
                          selectedColor: statusColor.withAlpha(22),
                          side: BorderSide(
                            color: selected
                                ? statusColor.withAlpha(110)
                                : AppColors.border,
                          ),
                          onSelected: (val) =>
                              admin.setStatusFilter(val ? status : null),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Orders List
          Expanded(
            child: admin.isLoading
                ? const SkeletonCardList(itemCount: 4)
                : admin.errorMessage != null
                    ? EmptyState(
                        isError: true,
                        icon: Icons.error_outline,
                        title: 'Unable to load orders',
                        message: admin.errorMessage!,
                      )
                    : orders.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_outlined,
                        title: 'No matching orders',
                        message:
                            'Try another search term or clear your status filters.',
                        actionLabel: (admin.statusFilter != null ||
                                admin.ordersSearchQuery.isNotEmpty)
                            ? 'Clear Filters'
                            : null,
                        onAction: () {
                          _searchController.clear();
                          admin.setOrdersSearchQuery('');
                          admin.setStatusFilter(null);
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.base,
                          AppSpacing.base,
                          AppSpacing.base,
                          96,
                        ),
                        itemCount: orders.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          final payColor = order.isPaid
                              ? AppColors.success
                              : AppColors.warning;
                          final payBg = order.isPaid
                              ? AppColors.successSurface
                              : AppColors.warningSurface;
                          final payMethodLabel =
                              order.paymentMethod == PaymentMethod.gcash
                                  ? 'GCash'
                                  : 'Cash';

                          return AppCard(
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                Routes.adminOrderDetails,
                                arguments: order.id,
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          order.orderNo,
                                          style: AppTextStyles.figure.copyWith(
                                            color: AppColors.cobalt,
                                          ),
                                        ),
                                        if (order.isWalkIn) ...[
                                          const SizedBox(width: AppSpacing.sm),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.sm,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.cobaltTint,
                                              borderRadius: AppRadius.tagAll,
                                            ),
                                            child: Text(
                                              'Walk-in',
                                              style:
                                                  AppTextStyles.label.copyWith(
                                                fontSize: 11,
                                                color: AppColors.cobalt,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    StatusChip(status: order.status),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      order.customerName,
                                      style: AppTextStyles.bodyMedium,
                                    ),
                                    Text(
                                      order.customerMobile,
                                      style: AppTextStyles.label,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${order.serviceName} • ${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit}',
                                  style: AppTextStyles.caption,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time,
                                      size: 14,
                                      color: AppColors.textMuted,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      Formatters.dateTime(order.scheduledAt),
                                      style: AppTextStyles.label,
                                    ),
                                  ],
                                ),
                                const LaundryTicketDivider(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                        vertical: AppSpacing.xs,
                                      ),
                                      decoration: BoxDecoration(
                                        color: payBg,
                                        borderRadius: AppRadius.tagAll,
                                        border: Border.all(
                                          color: payColor.withAlpha(80),
                                        ),
                                      ),
                                      child: Text(
                                        order.isPaid
                                            ? 'Paid ($payMethodLabel)'
                                            : 'Unpaid ($payMethodLabel)',
                                        style: AppTextStyles.label.copyWith(
                                          color: payColor,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      Formatters.peso(order.total),
                                      style: AppTextStyles.figure,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Add Walk-in Order'),
        onPressed: _showAddWalkInDialog,
      ),
    );
  }
}

class _WalkInOrderDialog extends StatefulWidget {
  final List<LaundryService> services;

  const _WalkInOrderDialog({required this.services});

  @override
  State<_WalkInOrderDialog> createState() => _WalkInOrderDialogState();
}

class _WalkInOrderDialogState extends State<_WalkInOrderDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController(text: '09');
  final _weightController = TextEditingController(text: '3.0');
  late LaundryService _selectedService;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedService = widget.services.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    try {
      final weight = double.parse(_weightController.text);
      await context.read<AdminProvider>().createWalkInOrder(
            customerName: _nameController.text,
            mobile: _mobileController.text,
            service: _selectedService,
            weight: weight,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Walk-in order created'),
          backgroundColor: AppColors.success,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.person_add_alt_1_outlined, color: AppColors.cobalt),
          SizedBox(width: AppSpacing.sm),
          Text('Add Walk-in Order', style: AppTextStyles.titleMedium),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Walk-in orders start as "Picked Up" at the shop.',
                style: AppTextStyles.label,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => Validators.required(v, 'Customer name'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: Validators.mobile,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<LaundryService>(
                isExpanded: true,
                initialValue: _selectedService,
                decoration: const InputDecoration(labelText: 'Service'),
                items: widget.services
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(
                          '${s.name} (${Formatters.peso(s.rate)}/${s.unitLabel})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedService = val);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Initial Weighed Quantity',
                  suffixText: _selectedService.unitLabel,
                  prefixIcon: const Icon(Icons.scale_outlined),
                ),
                validator: (v) =>
                    Validators.positiveNumber(v, 'Quantity/Weight'),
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
          label: 'Create Order',
          isFullWidth: false,
          isLoading: _isSubmitting,
          onPressed: _submit,
        ),
      ],
    );
  }
}
