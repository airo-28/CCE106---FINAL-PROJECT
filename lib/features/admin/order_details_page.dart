import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/services/business_rules.dart';
import '../../data/services/permissions.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';
import '../shared/shared.dart';

class OrderDetailsPage extends StatefulWidget {
  final String orderId;

  const OrderDetailsPage({super.key, required this.orderId});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  final _weightFormKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  bool _weightInitialized = false;
  bool _isUpdating = false;

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveWeight(LaundryOrder order) async {
    if (!(_weightFormKey.currentState?.validate() ?? false)) return;
    final parsed = double.tryParse(_weightController.text);
    if (parsed == null || parsed <= 0) return;

    await context.read<AdminProvider>().updateOrderWeight(order.id, parsed);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Weight updated to ${parsed.toStringAsFixed(1)} ${order.serviceUnit}. Total: ${Formatters.peso(BusinessRules.total(order.serviceRate, parsed, order.returnMethod))}',
        ),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _handleMoveStatus(LaundryOrder order) async {
    if (_isUpdating) return;
    final next = order.status.next;
    if (next == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order is already Completed')),
      );
      return;
    }

    if (next == OrderStatus.completed && !order.isPaid) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.warning),
              SizedBox(width: AppSpacing.sm),
              Text('Unpaid Order Notice', style: AppTextStyles.titleMedium),
            ],
          ),
          content: Text(
            'This order (${order.orderNo}) has not been marked as paid (${Formatters.peso(order.total)} due). Mark as Completed anyway?',
            style: AppTextStyles.body,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            PrimaryButton(
              label: 'Complete Anyway',
              backgroundColor: AppColors.warning,
              isFullWidth: false,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      );

      if (confirm != true) return;
    }

    if (!mounted) return;
    setState(() => _isUpdating = true);

    try {
      final uid = context.read<AuthProvider>().currentUser?.id ?? '';
      final warnings = await context
          .read<AdminProvider>()
          .advanceOrderStatus(order, performedBy: uid);
      if (!mounted) return;
      final hasWarnings = warnings.isNotEmpty;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hasWarnings
                ? 'Moved to ${next.label}. Low stock: ${warnings.join(', ')}'
                : 'Status updated to ${next.label}',
          ),
          backgroundColor: hasWarnings ? AppColors.warning : AppColors.success,
          duration: Duration(seconds: hasWarnings ? 5 : 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update status: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _handleMarkAsPaid(LaundryOrder order) async {
    if (_isUpdating) return;
    setState(() => _isUpdating = true);
    try {
      await context.read<AdminProvider>().markOrderPaid(order.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order marked as Paid'),
          backgroundColor: AppColors.success,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersProv = context.watch<OrdersProvider>();
    final role = context.select<AuthProvider, UserRole>((a) => a.role);
    final canAdvanceStatus = Permissions.canAdvanceOrderStatus(role);
    final canMarkPaid = Permissions.canMarkPaid(role);

    return StreamBuilder<LaundryOrder?>(
      stream: ordersProv.watchOrder(widget.orderId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SkeletonCardList(itemCount: 3);
        }

        if (snapshot.hasError) {
          return const EmptyState(
            isError: true,
            icon: Icons.error_outline,
            title: 'Unable to load order',
            message: 'Please try again in a moment.',
          );
        }

        final order = snapshot.data;
        if (order == null) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Order not found',
            message: 'This order may have been removed.',
          );
        }

        if (!_weightInitialized) {
          _weightController.text = order.effectiveQuantity.toStringAsFixed(1);
          _weightInitialized = true;
        }

        final nextStatus = order.status.next;
        final payMethodLabel =
            order.paymentMethod == PaymentMethod.gcash ? 'GCash' : 'Cash';

        return Scaffold(
          body: SingleChildScrollView(
            padding: AppSpacing.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Customer & Order Header
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.orderNo,
                            style: AppTextStyles.figureLarge.copyWith(
                              color: AppColors.cobalt,
                            ),
                          ),
                          StatusChip(status: order.status),
                        ],
                      ),
                      const LaundryTicketDivider(),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            order.customerName,
                            style: AppTextStyles.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_outlined,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            order.customerMobile,
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                      if (order.address != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                order.address!.displayFull,
                                style: AppTextStyles.caption,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.base),

                // Service & Weight Adjustment
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Service & Weight Adjustment',
                        style: AppTextStyles.titleMedium,
                      ),
                      const LaundryTicketDivider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.serviceName,
                            style: AppTextStyles.bodyMedium,
                          ),
                          Text(
                            '${Formatters.peso(order.serviceRate)} / ${order.serviceUnit}',
                            style: AppTextStyles.figure.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: Form(
                              key: _weightFormKey,
                              child: TextFormField(
                                controller: _weightController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Final Weighed Quantity',
                                  suffixText: order.serviceUnit,
                                  prefixIcon: const Icon(Icons.scale_outlined),
                                ),
                                validator: (v) =>
                                    Validators.positiveNumber(v, 'Weight'),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          PrimaryButton(
                            label: 'Save Weight',
                            isFullWidth: false,
                            onPressed: () => _handleSaveWeight(order),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.base),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Subtotal (${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit})',
                            style: AppTextStyles.caption,
                          ),
                          Text(
                            Formatters.peso(order.subtotal),
                            style: AppTextStyles.figure.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Delivery Fee',
                            style: AppTextStyles.caption,
                          ),
                          Text(
                            Formatters.peso(order.deliveryFee),
                            style: AppTextStyles.figure.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                      const LaundryTicketDivider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            order.isEstimated
                                ? 'Estimated Total'
                                : 'Final Total',
                            style: AppTextStyles.titleMedium,
                          ),
                          Text(
                            Formatters.peso(order.total),
                            style: AppTextStyles.figureLarge.copyWith(
                              color: AppColors.cobalt,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.base),

                // Payment Status
                AppCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Payment Status',
                            style: AppTextStyles.label,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            order.isPaid
                                ? 'Paid ($payMethodLabel)'
                                : 'Unpaid ($payMethodLabel)',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: order.isPaid
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                      if (!order.isPaid && canMarkPaid)
                        PrimaryButton(
                          label: 'Mark as Paid',
                          icon: Icons.check_circle_outline,
                          backgroundColor: AppColors.success,
                          isFullWidth: false,
                          isLoading: _isUpdating,
                          onPressed: () => _handleMarkAsPaid(order),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.base),

                // Update Order Status Stepper
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: canAdvanceStatus
                            ? 'Update Order Status'
                            : 'Order Status',
                        subtitle: canAdvanceStatus
                            ? 'Orders advance forward one step at a time.'
                            : 'Only admins can advance order status.',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Stepper(
                        physics: const NeverScrollableScrollPhysics(),
                        currentStep: order.status.stepIndex,
                        controlsBuilder: (_, _) => const SizedBox.shrink(),
                        steps: OrderStatus.values.map((s) {
                          final idx = s.stepIndex;
                          final isDone = idx < order.status.stepIndex;
                          final isCurrent = idx == order.status.stepIndex;
                          return Step(
                            title: Text(
                              s.label,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: isCurrent
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isCurrent
                                    ? AppColors.cobalt
                                    : (isDone
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted),
                              ),
                            ),
                            subtitle: order.statusHistory[s] != null
                                ? Text(
                                    Formatters.dateTime(
                                      order.statusHistory[s]!,
                                    ),
                                    style: AppTextStyles.label,
                                  )
                                : null,
                            isActive: idx <= order.status.stepIndex,
                            state: isDone
                                ? StepState.complete
                                : (isCurrent
                                    ? StepState.editing
                                    : StepState.indexed),
                            content: const SizedBox.shrink(),
                          );
                        }).toList(),
                      ),
                      if (canAdvanceStatus) ...[
                        const SizedBox(height: AppSpacing.md),
                        PrimaryButton(
                          icon: Icons.arrow_forward,
                          label: nextStatus != null
                              ? 'Move to next status: "${nextStatus.label}"'
                              : 'Order Completed (Final Status)',
                          isLoading: _isUpdating,
                          onPressed: nextStatus != null
                              ? () => _handleMoveStatus(order)
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
              ],
            ),
          ),
        );
      },
    );
  }
}
