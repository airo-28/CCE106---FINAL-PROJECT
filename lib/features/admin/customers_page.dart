import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/admin_provider.dart';
import '../shared/shared.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCustomerDetails(AppUser customer, int orderCount) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.sheetTop,
        ),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.cobaltTint,
                  child: Text(
                    customer.firstName.isNotEmpty
                        ? customer.firstName[0].toUpperCase()
                        : 'C',
                    style: AppTextStyles.titleLarge.copyWith(
                      color: AppColors.cobalt,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.base),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.fullName,
                        style: AppTextStyles.titleMedium,
                      ),
                      Text(customer.email, style: AppTextStyles.caption),
                      Text(customer.mobile, style: AppTextStyles.label),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cobaltTint,
                    borderRadius: AppRadius.tagAll,
                  ),
                  child: Text(
                    '$orderCount orders',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.cobalt,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppTextStyles.tabular,
                    ),
                  ),
                ),
              ],
            ),
            const LaundryTicketDivider(),
            const Text(
              'Saved Addresses in Tulunan',
              style: AppTextStyles.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (customer.savedAddresses.isEmpty)
              const Text('No saved addresses', style: AppTextStyles.caption)
            else
              ...customer.savedAddresses.map((a) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.cobalt,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          a.displayFull,
                          style: AppTextStyles.caption,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Close',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final customers = admin.customersListFiltered;

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: AppSpacing.page,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search customer name, phone, or barangay',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          admin.setCustomerSearchQuery('');
                        },
                      )
                    : null,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
              onChanged: admin.setCustomerSearchQuery,
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: AppSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surfaceRaised,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${customers.length} Registered Customers',
                  style: AppTextStyles.bodyMedium,
                ),
                const Text('Tulunan, Cotabato', style: AppTextStyles.label),
              ],
            ),
          ),

          Expanded(
            child: admin.isLoading
                ? const SkeletonCardList(itemCount: 4)
                : admin.errorMessage != null
                    ? EmptyState(
                        isError: true,
                        icon: Icons.error_outline,
                        title: 'Unable to load customers',
                        message: admin.errorMessage!,
                      )
                    : customers.isEmpty
                    ? const EmptyState(
                        icon: Icons.people_outline,
                        title: 'No customers found',
                        message: 'Try adjusting your search query.',
                      )
                    : ListView.separated(
                        padding: AppSpacing.page,
                        itemCount: customers.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final customer = customers[index];
                          final primaryAddress =
                              customer.savedAddresses.firstOrNull;

                          return FutureBuilder<int>(
                            future: admin.getCustomerOrderCount(customer.id),
                            builder: (context, snapshot) {
                              final orderCount = snapshot.data ?? 0;

                              return AppCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                onTap: () =>
                                    _showCustomerDetails(customer, orderCount),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                  ),
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.cobaltTint,
                                    child: Text(
                                      customer.firstName.isNotEmpty
                                          ? customer.firstName[0].toUpperCase()
                                          : 'C',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.cobalt,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    customer.fullName,
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 2),
                                      Text(
                                        '${customer.mobile} • ${customer.email}',
                                        style: AppTextStyles.label,
                                      ),
                                      if (primaryAddress != null)
                                        Text(
                                          'Brgy. ${primaryAddress.barangay}, Tulunan',
                                          style: AppTextStyles.label,
                                        ),
                                    ],
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: AppSpacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.cobaltTint,
                                      borderRadius: AppRadius.tagAll,
                                    ),
                                    child: Text(
                                      '$orderCount orders',
                                      style: AppTextStyles.label.copyWith(
                                        color: AppColors.cobalt,
                                        fontWeight: FontWeight.w600,
                                        fontFeatures: AppTextStyles.tabular,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
