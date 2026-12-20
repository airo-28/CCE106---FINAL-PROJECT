import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/services/inventory_rules.dart';
import '../../data/services/permissions.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventory_provider.dart';
import '../shared/shared.dart';

class InventoryItemDetailsPage extends StatelessWidget {
  final String itemId;

  const InventoryItemDetailsPage({super.key, required this.itemId});

  Future<void> _showRestockDialog(
    BuildContext context,
    InventoryItem item,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _RestockDialog(item: item),
    );
  }

  Future<void> _showAdjustDialog(
    BuildContext context,
    InventoryItem item,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _AdjustDialog(item: item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.read<InventoryProvider>();
    final role = context.select<AuthProvider, UserRole>((a) => a.role);
    final canManage = Permissions.canManageInventory(role);

    return StreamBuilder<InventoryItem?>(
      stream: inv.watchItem(itemId),
      builder: (context, itemSnap) {
        if (itemSnap.connectionState == ConnectionState.waiting) {
          return const SkeletonCardList(itemCount: 3);
        }
        final item = itemSnap.data;
        if (item == null) {
          return const EmptyState(
            icon: Icons.inventory_2_outlined,
            svgIcon: 'empty_inventory',
            title: 'Item not found',
            message: 'This inventory item may have been removed.',
          );
        }

        final status = InventoryRules.stockStatus(item);

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            _DetailsHero(item: item, status: status),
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
                  _StockOverviewCard(
                    item: item,
                    status: status,
                    canManage: canManage,
                    onRestock: () => _showRestockDialog(context, item),
                    onAdjust: () => _showAdjustDialog(context, item),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const SectionHeader(
                    title: 'Movement History',
                    subtitle: 'Restocks, order usage, and stock adjustments',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  StreamBuilder<List<StockMovement>>(
                    stream: inv.watchMovements(itemId),
                    builder: (context, movSnap) {
                      if (movSnap.connectionState == ConnectionState.waiting) {
                        return const SkeletonCardList(
                          itemCount: 3,
                          padding: EdgeInsets.zero,
                        );
                      }
                      final movements = movSnap.data ?? [];
                      if (movements.isEmpty) {
                        return AppCard(
                          padding: EdgeInsets.zero,
                          child: const EmptyState(
                            icon: Icons.history_outlined,
                            title: 'No movements yet',
                            message: 'Restocks, order usage, and adjustments will appear here.',
                          ),
                        );
                      }

                      return Column(
                        children: movements
                            .map(
                              (m) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: _MovementCard(
                                  movement: m,
                                  unitLabel: item.unit.label,
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

Color _statusAccent(StockStatus status) {
  switch (status) {
    case StockStatus.ok:
      return AppColors.success;
    case StockStatus.low:
      return AppColors.warning;
    case StockStatus.out:
      return AppColors.error;
  }
}

String _statusMessage(StockStatus status) {
  switch (status) {
    case StockStatus.ok:
      return 'Stock is comfortably above the reorder level.';
    case StockStatus.low:
      return 'At or below the reorder level. Plan a restock soon.';
    case StockStatus.out:
      return 'Out of stock. Restock before the next wash.';
  }
}

class _DetailsHero extends StatelessWidget {
  final InventoryItem item;
  final StockStatus status;

  const _DetailsHero({required this.item, required this.status});

  @override
  Widget build(BuildContext context) {
    return BrandHero(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(28),
              borderRadius: AppRadius.controlAll,
              border: Border.all(color: Colors.white.withAlpha(64)),
            ),
            alignment: Alignment.center,
            child: AppSvgIcon(
              AppSvgIcon.forInventoryCategory(item.category),
              size: 28,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  item.category.label,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withAlpha(222),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StockStatusBadge(status: status),
        ],
      ),
    );
  }
}

class _StockOverviewCard extends StatelessWidget {
  final InventoryItem item;
  final StockStatus status;
  final bool canManage;
  final VoidCallback onRestock;
  final VoidCallback onAdjust;

  const _StockOverviewCard({
    required this.item,
    required this.status,
    required this.canManage,
    required this.onRestock,
    required this.onAdjust,
  });

  @override
  Widget build(BuildContext context) {
    final accent = _statusAccent(status);
    final stockColor = switch (status) {
      StockStatus.ok => AppColors.navy,
      StockStatus.low => AppColors.warning,
      StockStatus.out => AppColors.error,
    };

    return AppCard(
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
                    const Text('Current Stock', style: AppTextStyles.label),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${item.currentStock.toStringAsFixed(1)} ${item.unit.label}',
                        style: AppTextStyles.figureLarge.copyWith(
                          color: stockColor,
                          fontSize: 26,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Reorder Level: ${item.reorderLevel.toStringAsFixed(1)} ${item.unit.label}',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (item.unitCost != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Unit Cost: ${Formatters.peso(item.unitCost!)} / ${item.unit.label}',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          StockLevelBar(
            currentStock: item.currentStock,
            reorderLevel: item.reorderLevel,
            status: status,
            height: 12,
            semanticsLabel:
                '${item.name} stock level ${item.currentStock.toStringAsFixed(1)} ${item.unit.label}, '
                'reorder level ${item.reorderLevel.toStringAsFixed(1)} ${item.unit.label}, '
                '${status.label}',
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                status == StockStatus.ok
                    ? Icons.check_circle_outline
                    : Icons.info_outline,
                size: 14,
                color: accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _statusMessage(status),
                  style: AppTextStyles.label.copyWith(color: accent),
                ),
              ),
            ],
          ),
          if (canManage) ...[
            const LaundryTicketDivider(),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Restock',
                    icon: Icons.add_box_outlined,
                    onPressed: onRestock,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SecondaryButton(
                    label: 'Adjust',
                    icon: Icons.tune_outlined,
                    onPressed: onAdjust,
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

({Color color, Color surface, IconData icon}) _movementStyle(
  StockMovementType type,
) {
  switch (type) {
    case StockMovementType.restock:
      return (
        color: AppColors.success,
        surface: AppColors.successSurface,
        icon: Icons.add_box_outlined,
      );
    case StockMovementType.usage:
      return (
        color: AppColors.cobalt,
        surface: AppColors.cobaltTint,
        icon: Icons.local_laundry_service_outlined,
      );
    case StockMovementType.adjustment:
      return (
        color: AppColors.warning,
        surface: AppColors.warningSurface,
        icon: Icons.tune_outlined,
      );
    case StockMovementType.waste:
      return (
        color: AppColors.error,
        surface: AppColors.errorSurface,
        icon: Icons.delete_outline,
      );
  }
}

class _MovementCard extends StatelessWidget {
  final StockMovement movement;
  final String unitLabel;

  const _MovementCard({required this.movement, required this.unitLabel});

  @override
  Widget build(BuildContext context) {
    final style = _movementStyle(movement.type);
    final isPositive = movement.quantityChange >= 0;
    final sign = isPositive ? '+' : '';
    final amountColor = isPositive ? AppColors.success : AppColors.error;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: style.surface,
              borderRadius: AppRadius.controlAll,
            ),
            alignment: Alignment.center,
            child: Icon(style.icon, size: 19, color: style.color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.type.label,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (movement.note.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(movement.note, style: AppTextStyles.caption),
                ],
                if (movement.orderNo != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Order ${movement.orderNo}',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.cobalt,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      size: 12,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        Formatters.dateTime(movement.createdAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 112),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                '$sign${movement.quantityChange.toStringAsFixed(1)} $unitLabel',
                style: AppTextStyles.figure.copyWith(color: amountColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RestockDialog extends StatefulWidget {
  final InventoryItem item;

  const _RestockDialog({required this.item});

  @override
  State<_RestockDialog> createState() => _RestockDialogState();
}

class _RestockDialogState extends State<_RestockDialog> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final qty = double.parse(_qtyController.text.trim());
      final uid = context.read<AuthProvider>().currentUser?.id ?? '';
      await context.read<InventoryProvider>().restockItem(
        itemId: widget.item.id,
        quantity: qty,
        createdBy: uid,
        note: _noteController.text.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Restock failed: $e'),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() => _isSubmitting = false);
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
              color: AppColors.successSurface,
              borderRadius: AppRadius.controlAll,
            ),
            child: const Icon(
              Icons.add_box_outlined,
              size: 19,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Restock ${widget.item.name}',
              style: AppTextStyles.titleMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cobaltTint,
                  borderRadius: AppRadius.tagAll,
                ),
                child: Text(
                  'Current stock: ${widget.item.currentStock.toStringAsFixed(1)} ${widget.item.unit.label}',
                  style: AppTextStyles.label.copyWith(color: AppColors.cobalt),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _qtyController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Quantity Added (${widget.item.unit.label})',
                  prefixIcon: const Icon(Icons.add_circle_outline),
                ),
                validator: (v) => Validators.positiveNumber(v, 'Quantity'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Note (Optional)',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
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
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: const Text('Restock'),
        ),
      ],
    );
  }
}

class _AdjustDialog extends StatefulWidget {
  final InventoryItem item;

  const _AdjustDialog({required this.item});

  @override
  State<_AdjustDialog> createState() => _AdjustDialogState();
}

class _AdjustDialogState extends State<_AdjustDialog> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();
  StockMovementType _type = StockMovementType.adjustment;
  bool _isDeduction = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final rawQty = double.parse(_qtyController.text.trim());
      final signedQty = (_type == StockMovementType.waste || _isDeduction)
          ? -rawQty
          : rawQty;
      final uid = context.read<AuthProvider>().currentUser?.id ?? '';

      await context.read<InventoryProvider>().adjustItem(
        itemId: widget.item.id,
        quantityChange: signedQty,
        type: _type,
        createdBy: uid,
        note: _noteController.text.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Adjustment failed: $e'),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.xl,
      ),
      title: Text('Adjust ${widget.item.name}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<StockMovementType>(
                isExpanded: true,
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(
                    value: StockMovementType.adjustment,
                    child: Text('Adjustment'),
                  ),
                  DropdownMenuItem(
                    value: StockMovementType.waste,
                    child: Text('Waste / Spillage'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _type = v;
                      if (_type == StockMovementType.waste) _isDeduction = true;
                    });
                  }
                },
              ),
              if (_type == StockMovementType.adjustment) ...[
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Subtract (-)')),
                    ButtonSegment(value: false, label: Text('Add (+)')),
                  ],
                  selected: {_isDeduction},
                  onSelectionChanged: (s) =>
                      setState(() => _isDeduction = s.first),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _qtyController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Quantity (${widget.item.unit.label})',
                ),
                validator: (v) => Validators.positiveNumber(v, 'Quantity'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Reason (Required)',
                ),
                validator: (v) => Validators.required(v, 'Reason'),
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
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
