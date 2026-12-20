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
          insetPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.xl,
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.warning),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Unpaid Order Notice',
                  style: AppTextStyles.titleMedium,
                ),
              ),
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
      final warnings = await context.read<AdminProvider>().advanceOrderStatus(
        order,
        performedBy: uid,
      );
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
        final payMethodLabel = order.paymentMethod == PaymentMethod.gcash
            ? 'GCash'
            : 'Cash';

        return Scaffold(
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              _OrderHero(order: order),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.base,
                  AppSpacing.lg,
                  AppSpacing.base,
                  AppSpacing.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ServiceWeightCard(
                      order: order,
                      formKey: _weightFormKey,
                      weightController: _weightController,
                      onSaveWeight: () => _handleSaveWeight(order),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    _PaymentStatusCard(
                      order: order,
                      payMethodLabel: payMethodLabel,
                      canMarkPaid: canMarkPaid,
                      isUpdating: _isUpdating,
                      onMarkPaid: () => _handleMarkAsPaid(order),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    _StatusTimelineCard(
                      order: order,
                      nextStatus: nextStatus,
                      canAdvanceStatus: canAdvanceStatus,
                      isUpdating: _isUpdating,
                      onAdvance: () => _handleMoveStatus(order),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrderHero extends StatelessWidget {
  final LaundryOrder order;

  const _OrderHero({required this.order});

  @override
  Widget build(BuildContext context) {
    final mutedWhite = Colors.white.withAlpha(215);
    return BrandHero(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order details',
                      style: AppTextStyles.label.copyWith(color: mutedWhite),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      order.orderNo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.figureLarge.copyWith(
                        color: Colors.white,
                        fontSize: 24,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: AppRadius.tagAll,
                ),
                child: StatusChip(status: order.status),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          Row(
            children: [
              Icon(Icons.person_outline, size: 17, color: mutedWhite),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  order.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(Icons.phone_outlined, size: 16, color: mutedWhite),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  order.customerMobile,
                  style: AppTextStyles.caption.copyWith(color: mutedWhite),
                ),
              ),
            ],
          ),
          if (order.address != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: mutedWhite),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    order.address!.displayFull,
                    style: AppTextStyles.caption.copyWith(color: mutedWhite),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _CardTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.cobalt.withAlpha(22),
            borderRadius: AppRadius.controlAll,
          ),
          child: Icon(icon, size: 18, color: AppColors.cobalt),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(title, style: AppTextStyles.titleMedium)),
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;

  const _AmountRow({
    required this.label,
    required this.value,
    this.labelStyle,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 3,
          child: Text(label, style: labelStyle ?? AppTextStyles.caption),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              value,
              style: valueStyle ?? AppTextStyles.figure.copyWith(fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceWeightCard extends StatelessWidget {
  final LaundryOrder order;
  final GlobalKey<FormState> formKey;
  final TextEditingController weightController;
  final VoidCallback onSaveWeight;

  const _ServiceWeightCard({
    required this.order,
    required this.formKey,
    required this.weightController,
    required this.onSaveWeight,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardTitle(
            icon: Icons.local_laundry_service_outlined,
            title: 'Service & Weight Adjustment',
          ),
          const LaundryTicketDivider(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  order.serviceName,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${Formatters.peso(order.serviceRate)} / ${order.serviceUnit}',
                style: AppTextStyles.figure.copyWith(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 360;
              final field = Form(
                key: formKey,
                child: TextFormField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Final Weighed Quantity',
                    suffixText: order.serviceUnit,
                    prefixIcon: const Icon(Icons.scale_outlined),
                  ),
                  validator: (v) => Validators.positiveNumber(v, 'Weight'),
                ),
              );
              final button = PrimaryButton(
                label: 'Save Weight',
                icon: Icons.save_outlined,
                isFullWidth: stacked,
                onPressed: onSaveWeight,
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
          const SizedBox(height: AppSpacing.base),
          _AmountRow(
            label:
                'Subtotal (${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit})',
            value: Formatters.peso(order.subtotal),
          ),
          const SizedBox(height: AppSpacing.xs),
          _AmountRow(
            label: 'Delivery Fee',
            value: Formatters.peso(order.deliveryFee),
          ),
          const LaundryTicketDivider(),
          _AmountRow(
            label: order.isEstimated ? 'Estimated Total' : 'Final Total',
            labelStyle: AppTextStyles.titleMedium,
            value: Formatters.peso(order.total),
            valueStyle: AppTextStyles.figureLarge.copyWith(
              color: AppColors.cobalt,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentStatusCard extends StatelessWidget {
  final LaundryOrder order;
  final String payMethodLabel;
  final bool canMarkPaid;
  final bool isUpdating;
  final VoidCallback onMarkPaid;

  const _PaymentStatusCard({
    required this.order,
    required this.payMethodLabel,
    required this.canMarkPaid,
    required this.isUpdating,
    required this.onMarkPaid,
  });

  @override
  Widget build(BuildContext context) {
    final isPaid = order.isPaid;
    final accent = isPaid ? AppColors.success : AppColors.error;
    final surface = isPaid ? AppColors.successSurface : AppColors.errorSurface;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: AppRadius.controlAll,
                ),
                child: Icon(
                  isPaid ? Icons.verified_outlined : Icons.payments_outlined,
                  size: 20,
                  color: accent,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Payment Status', style: AppTextStyles.label),
                    const SizedBox(height: 2),
                    Text(
                      isPaid
                          ? 'Paid ($payMethodLabel)'
                          : 'Unpaid ($payMethodLabel)',
                      style: AppTextStyles.titleMedium.copyWith(color: accent),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isPaid
                          ? 'Payment has been confirmed for this order.'
                          : 'Collect payment to complete this transaction.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!isPaid && canMarkPaid) ...[
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Mark as Paid',
              icon: Icons.check_circle_outline,
              backgroundColor: AppColors.success,
              isLoading: isUpdating,
              onPressed: onMarkPaid,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusTimelineCard extends StatelessWidget {
  final LaundryOrder order;
  final OrderStatus? nextStatus;
  final bool canAdvanceStatus;
  final bool isUpdating;
  final VoidCallback onAdvance;

  const _StatusTimelineCard({
    required this.order,
    required this.nextStatus,
    required this.canAdvanceStatus,
    required this.isUpdating,
    required this.onAdvance,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: canAdvanceStatus ? 'Update Order Status' : 'Order Status',
            subtitle: canAdvanceStatus
                ? 'Orders advance forward one step at a time.'
                : 'Only admins can advance order status.',
          ),
          const SizedBox(height: AppSpacing.lg),
          ...List.generate(OrderStatus.values.length, (index) {
            final status = OrderStatus.values[index];
            return _StatusStepRow(
              status: status,
              order: order,
              isLast: index == OrderStatus.values.length - 1,
            );
          }),
          if (canAdvanceStatus) ...[
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              icon: Icons.arrow_forward,
              label: nextStatus != null
                  ? 'Move to next status: "${nextStatus!.label}"'
                  : 'Order Completed (Final Status)',
              isLoading: isUpdating,
              onPressed: nextStatus != null ? onAdvance : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusStepRow extends StatelessWidget {
  final OrderStatus status;
  final LaundryOrder order;
  final bool isLast;

  const _StatusStepRow({
    required this.status,
    required this.order,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final idx = status.stepIndex;
    final isDone = idx < order.status.stepIndex;
    final isCurrent = idx == order.status.stepIndex;
    final statusColor = StatusChip.getStatusColor(status);
    final statusTextColor = StatusChip.getStatusTextColor(status);
    final timestamp = order.statusHistory[status];
    final isReached = isDone || isCurrent;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDone
                        ? statusColor
                        : (isCurrent
                              ? statusColor.withAlpha(34)
                              : AppColors.surfaceRaised),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isReached ? statusColor : AppColors.border,
                      width: 1.5,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : isCurrent
                      ? Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        )
                      : Text(
                          '${idx + 1}',
                          style: AppTextStyles.label.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      decoration: BoxDecoration(
                        color: isDone
                            ? statusColor.withAlpha(120)
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: 1,
                bottom: isLast ? 0 : AppSpacing.base,
              ),
              child: Align(
                alignment: Alignment.topLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.label,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: isCurrent
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isCurrent
                            ? statusTextColor
                            : (isDone
                                  ? AppColors.textPrimary
                                  : AppColors.textMuted),
                      ),
                    ),
                    if (timestamp != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        Formatters.dateTime(timestamp),
                        style: AppTextStyles.label,
                      ),
                    ],
                    if (isCurrent) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Current status',
                        style: AppTextStyles.label.copyWith(
                          fontSize: 11,
                          color: statusTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
