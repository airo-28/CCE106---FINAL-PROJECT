import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/services/inventory_rules.dart';
import '../../data/services/permissions.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventory_provider.dart';
import '../shared/shared.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final _searchController = TextEditingController();
  InventoryCategory? _selectedCategory;

  static const _quickAddPresets = [
    (
      name: 'Detergent',
      category: InventoryCategory.detergent,
      unit: InventoryUnit.g,
    ),
    (
      name: 'Fabric Conditioner',
      category: InventoryCategory.fabricConditioner,
      unit: InventoryUnit.ml,
    ),
    (
      name: 'Fragrance',
      category: InventoryCategory.fragrance,
      unit: InventoryUnit.ml,
    ),
    (
      name: 'Bleach / Stain Remover',
      category: InventoryCategory.bleachStain,
      unit: InventoryUnit.ml,
    ),
    (
      name: 'Laundry Bags',
      category: InventoryCategory.packaging,
      unit: InventoryUnit.pcs,
    ),
    (
      name: 'Hangers',
      category: InventoryCategory.packaging,
      unit: InventoryUnit.pcs,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showAddItemDialog({
    String? initialName,
    InventoryCategory? initialCategory,
    InventoryUnit? initialUnit,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _AddInventoryItemDialog(
        initialName: initialName,
        initialCategory: initialCategory,
        initialUnit: initialUnit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inv = context.watch<InventoryProvider>();
    final role = context.select<AuthProvider, UserRole>((a) => a.role);
    final canManage = Permissions.canManageInventory(role);

    if (inv.isLoading) {
      return const SkeletonCardList(itemCount: 4);
    }
    if (inv.errorMessage != null) {
      return EmptyState(
        isError: true,
        icon: Icons.error_outline,
        title: 'Unable to load inventory',
        message: inv.errorMessage!,
      );
    }

    final query = _searchController.text.trim().toLowerCase();
    final filtered = inv.items.where((item) {
      final matchesCategory =
          _selectedCategory == null || item.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.category.label.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: _showAddItemDialog,
              icon: const Icon(Icons.add),
              label: const Text('Add Item'),
            )
          : null,
      body: Column(
        children: [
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
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search supplies',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: AppSpacing.xs + 2,
                    runSpacing: AppSpacing.xs + 2,
                    children: [
                      _CategoryFilterChip(
                        label: 'All',
                        selected: _selectedCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                      ...InventoryCategory.values.map((cat) {
                        final selected = _selectedCategory == cat;
                        return _CategoryFilterChip(
                          label: cat.label,
                          selected: selected,
                          onSelected: (_) => setState(
                            () => _selectedCategory = selected ? null : cat,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: inv.items.isEmpty
                ? SingleChildScrollView(
                    padding: AppSpacing.page,
                    child: Column(
                      children: [
                        EmptyState(
                          icon: Icons.inventory_2_outlined,
                          svgIcon: 'empty_inventory',
                          title: 'No inventory items yet',
                          message: 'Add supplies manually or tap a quick-add preset below to pre-fill the form.',
                          actionLabel: canManage ? 'Add Item' : null,
                          onAction: canManage ? _showAddItemDialog : null,
                        ),
                        if (canManage) ...[
                          const SizedBox(height: AppSpacing.base),
                          AppCard(
                            padding: const EdgeInsets.all(AppSpacing.base),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: AppColors.cobaltTint,
                                        borderRadius: AppRadius.controlAll,
                                      ),
                                      child: const Icon(
                                        Icons.bolt_outlined,
                                        size: 18,
                                        color: AppColors.cobalt,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    const Expanded(
                                      child: Text(
                                        'Quick-add common supplies',
                                        style: TextStyle(
                                          fontFamily: AppTextStyles.fontFamily,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                const Text(
                                  'Tap a preset to pre-fill the Add Supply Item form.',
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.label,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.sm,
                                  alignment: WrapAlignment.center,
                                  children: _quickAddPresets.map((preset) {
                                    return ActionChip(
                                      avatar: AppSvgIcon(
                                        AppSvgIcon.forInventoryCategory(
                                          preset.category,
                                        ),
                                        size: 16,
                                        color: AppColors.cobalt,
                                      ),
                                      label: Text(preset.name),
                                      onPressed: () => _showAddItemDialog(
                                        initialName: preset.name,
                                        initialCategory: preset.category,
                                        initialUnit: preset.unit,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                : filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.search_off_outlined,
                    svgIcon: 'empty_search',
                    title: 'No matching supplies',
                    message: 'Try clearing your search or category filter.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.base,
                      AppSpacing.md,
                      AppSpacing.base,
                      96,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final status = InventoryRules.stockStatus(item);
                      return StaggeredEntrance(
                        index: index,
                        child: _InventoryItemCard(
                          item: item,
                          status: status,
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              Routes.adminInventoryDetails,
                              arguments: item.id,
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

Color _stockStatusColor(StockStatus status) {
  switch (status) {
    case StockStatus.ok:
      return AppColors.success;
    case StockStatus.low:
      return AppColors.warning;
    case StockStatus.out:
      return AppColors.error;
  }
}

class _CategoryFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _CategoryFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelPadding: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      labelStyle: AppTextStyles.label.copyWith(
        fontSize: 11,
        color: selected ? Colors.white : AppColors.textSecondary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      selectedColor: AppColors.cobalt,
      side: BorderSide(color: selected ? AppColors.cobalt : AppColors.border),
      onSelected: onSelected,
    );
  }
}

class _InventoryItemCard extends StatelessWidget {
  final InventoryItem item;
  final StockStatus status;
  final VoidCallback onTap;

  const _InventoryItemCard({
    required this.item,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final railColor = _stockStatusColor(status);
    final stockColor = switch (status) {
      StockStatus.ok => AppColors.navy,
      StockStatus.low => AppColors.warning,
      StockStatus.out => AppColors.error,
    };

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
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
                        color: AppColors.cobaltTint,
                        borderRadius: AppRadius.controlAll,
                      ),
                      alignment: Alignment.center,
                      child: AppSvgIcon(
                        AppSvgIcon.forInventoryCategory(item.category),
                        size: 22,
                        color: AppColors.cobalt,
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
                            style: AppTextStyles.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.category.label,
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StockStatusBadge(status: status),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    const Expanded(
                      child: Text('Current Stock', style: AppTextStyles.label),
                    ),
                    Text(
                      '${item.currentStock.toStringAsFixed(1)} ${item.unit.label}',
                      style: AppTextStyles.figure.copyWith(color: stockColor),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                StockLevelBar(
                  currentStock: item.currentStock,
                  reorderLevel: item.reorderLevel,
                  status: status,
                  semanticsLabel:
                      '${item.name} stock level ${item.currentStock.toStringAsFixed(1)} ${item.unit.label}, '
                      'reorder level ${item.reorderLevel.toStringAsFixed(1)} ${item.unit.label}, '
                      '${status.label}',
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Reorder ≤ ${item.reorderLevel.toStringAsFixed(1)} ${item.unit.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label,
                      ),
                    ),
                    if (item.unitCost != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${Formatters.peso(item.unitCost!)} / ${item.unit.label}',
                        maxLines: 1,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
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
                color: railColor,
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

class _AddInventoryItemDialog extends StatefulWidget {
  final String? initialName;
  final InventoryCategory? initialCategory;
  final InventoryUnit? initialUnit;

  const _AddInventoryItemDialog({
    this.initialName,
    this.initialCategory,
    this.initialUnit,
  });

  @override
  State<_AddInventoryItemDialog> createState() =>
      _AddInventoryItemDialogState();
}

class _AddInventoryItemDialogState extends State<_AddInventoryItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _stockController = TextEditingController(text: '0');
  final _reorderController = TextEditingController();
  final _costController = TextEditingController();

  late InventoryCategory _category;
  late InventoryUnit _unit;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _category = widget.initialCategory ?? InventoryCategory.detergent;
    _unit = widget.initialUnit ?? InventoryUnit.g;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _stockController.dispose();
    _reorderController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final stock = double.parse(_stockController.text.trim());
      final reorder = double.parse(_reorderController.text.trim());
      final costText = _costController.text.trim();
      final unitCost = costText.isEmpty ? null : double.tryParse(costText);

      final item = InventoryItem(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        category: _category,
        unit: _unit,
        currentStock: stock,
        reorderLevel: reorder,
        unitCost: unitCost,
        createdAt: DateTime.now(),
      );

      await context.read<InventoryProvider>().addItem(item);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add item: $e'),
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
              color: AppColors.cobaltTint,
              borderRadius: AppRadius.controlAll,
            ),
            child: const Icon(
              Icons.add_box_outlined,
              size: 19,
              color: AppColors.cobalt,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(
            child: Text('Add Supply Item', style: AppTextStyles.titleMedium),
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
                  labelText: 'Item Name',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (v) => Validators.required(v, 'Item name'),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<InventoryCategory>(
                isExpanded: true,
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: InventoryCategory.values
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.label, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<InventoryUnit>(
                isExpanded: true,
                initialValue: _unit,
                decoration: const InputDecoration(
                  labelText: 'Unit',
                  prefixIcon: Icon(Icons.straighten_outlined),
                ),
                items: InventoryUnit.values
                    .map(
                      (u) => DropdownMenuItem(
                        value: u,
                        child: Text(u.label, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _unit = v);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _stockController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Starting Stock (${_unit.label})',
                  prefixIcon: const Icon(Icons.inventory_outlined),
                ),
                validator: (v) {
                  final parsed = double.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'Enter 0 or a positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _reorderController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Low-Stock Reorder Level (${_unit.label})',
                  hintText: 'e.g. 200',
                  helperText: 'Flags Low when stock is at or below this level',
                  prefixIcon: const Icon(Icons.warning_amber_outlined),
                ),
                validator: (v) {
                  final parsed = double.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'Enter 0 or a positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _costController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Unit Cost (Optional, ₱/${_unit.label})',
                  prefixIcon: const Icon(Icons.payments_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final parsed = double.tryParse(v.trim());
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid cost';
                  }
                  return null;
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
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
