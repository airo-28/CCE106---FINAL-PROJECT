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
            title: 'Item not found',
            message: 'This inventory item may have been removed.',
          );
        }

        final status = InventoryRules.stockStatus(item);

        return ListView(
          padding: AppSpacing.page,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name, style: AppTextStyles.titleLarge),
                            const SizedBox(height: 2),
                            Text(
                              item.category.label,
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      _StatusBadge(status: status),
                    ],
                  ),
                  const LaundryTicketDivider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Current Stock',
                            style: AppTextStyles.label,
                          ),
                          Text(
                            '${item.currentStock.toStringAsFixed(1)} ${item.unit.label}',
                            style: AppTextStyles.figureLarge.copyWith(
                              color: status == StockStatus.ok
                                  ? AppColors.navy
                                  : (status == StockStatus.low
                                      ? AppColors.warning
                                      : AppColors.error),
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Reorder Level: ${item.reorderLevel.toStringAsFixed(1)} ${item.unit.label}',
                            style: AppTextStyles.caption,
                          ),
                          if (item.unitCost != null)
                            Text(
                              'Unit Cost: ${Formatters.peso(item.unitCost!)} / ${item.unit.label}',
                              style: AppTextStyles.caption,
                            ),
                        ],
                      ),
                    ],
                  ),
                  if (canManage) ...[
                    const SizedBox(height: AppSpacing.base),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Restock',
                            icon: Icons.add_box_outlined,
                            onPressed: () => _showRestockDialog(context, item),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.tune_outlined),
                            label: const Text('Adjust'),
                            onPressed: () => _showAdjustDialog(context, item),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'Movement History'),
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
                  return const EmptyState(
                    icon: Icons.history_outlined,
                    title: 'No movements yet',
                    message:
                        'Restocks, order usage, and adjustments will appear here.',
                  );
                }

                return Column(
                  children: movements.map((m) {
                    final isPositive = m.quantityChange >= 0;
                    final sign = isPositive ? '+' : '';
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
                                    m.type.label,
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                  if (m.note.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(m.note, style: AppTextStyles.caption),
                                  ],
                                  if (m.orderNo != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'Order ${m.orderNo}',
                                      style: AppTextStyles.label.copyWith(
                                        color: AppColors.cobalt,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 2),
                                  Text(
                                    Formatters.dateTime(m.createdAt),
                                    style: AppTextStyles.label,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '$sign${m.quantityChange.toStringAsFixed(1)} ${item.unit.label}',
                              style: AppTextStyles.figure.copyWith(
                                color: isPositive
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final StockStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      StockStatus.ok => (AppColors.successSurface, AppColors.success),
      StockStatus.low => (AppColors.warningSurface, AppColors.warning),
      StockStatus.out => (AppColors.errorSurface, AppColors.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.tagAll),
      child: Text(
        status.label,
        style: AppTextStyles.label.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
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
      title: Text('Restock ${widget.item.name}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _qtyController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Quantity Added (${widget.item.unit.label})',
              ),
              validator: (v) => Validators.positiveNumber(v, 'Quantity'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Note (Optional)'),
            ),
          ],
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
      final signedQty =
          (_type == StockMovementType.waste || _isDeduction) ? -rawQty : rawQty;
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
      title: Text('Adjust ${widget.item.name}'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<StockMovementType>(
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
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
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
