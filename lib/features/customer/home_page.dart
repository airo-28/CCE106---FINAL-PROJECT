import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../core/formatters.dart';
import '../../core/motion.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_draft_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/services_provider.dart';
import '../shared/shared.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final int _navIndex = 0;

  void _onNavigationItemTapped(int index) {
    if (index == _navIndex) return;
    if (index == 1) {
      Navigator.of(context).pushReplacementNamed(Routes.orderHistory);
    } else if (index == 2) {
      Navigator.of(context).pushReplacementNamed(Routes.profile);
    }
  }

  void _startBooking([LaundryService? service]) {
    final draft = context.read<OrderDraftProvider>();
    draft.reset();
    if (service != null) {
      draft.setService(service);
    } else {
      final services = context.read<ServicesProvider>().activeServices;
      if (services.isNotEmpty) draft.setService(services.first);
    }
    Navigator.of(context).pushNamed(Routes.selectService);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthProvider, AppUser?>((a) => a.currentUser);
    final servicesProv = context.watch<ServicesProvider>();
    final ordersProv = context.read<OrdersProvider>();
    final userName = user?.firstName ?? 'Customer';
    final now = DateTime.now();

    return Scaffold(
      appBar: WashNowAppBar(
        title: 'WashNow',
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications')),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<LaundryOrder>>(
        stream: user != null
            ? ordersProv.watchCustomerOrders(user.id)
            : const Stream.empty(),
        builder: (context, orderSnapshot) {
          if (orderSnapshot.hasError) {
            return const EmptyState(
              isError: true,
              icon: Icons.error_outline,
              title: 'Unable to load orders',
              message: 'Please try again in a moment.',
            );
          }

          final orders = orderSnapshot.data ?? [];
          final activeOrder = orders.where((o) => o.isActive).firstOrNull;
          final loadingOrder =
              orderSnapshot.connectionState == ConnectionState.waiting &&
              user != null;

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _HomeHeroHeader(
                    greeting: _greetingForHour(now.hour),
                    firstName: userName,
                  ),
                  if (activeOrder != null)
                    Positioned(
                      left: AppSpacing.base,
                      right: AppSpacing.base,
                      top: 136,
                      child: _HomeActiveOrderCard(
                        order: activeOrder,
                        onViewAll: () =>
                            Navigator.of(context)
                                .pushNamed(Routes.orderHistory),
                        onTrack: () {
                          Navigator.of(context).pushNamed(
                            Routes.orderTracking,
                            arguments: activeOrder.id,
                          );
                        },
                      ),
                    ),
                ],
              ),
              SizedBox(
                height: activeOrder != null
                    ? 192
                    : (loadingOrder ? AppSpacing.lg : AppSpacing.xl),
              ),
              if (loadingOrder)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.base),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(title: 'Active order'),
                      SizedBox(height: AppSpacing.sm),
                      SkeletonCardList(itemCount: 1, padding: EdgeInsets.zero),
                      SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: 'Our services',
                      trailing: Text(
                        '${servicesProv.activeServices.length} available',
                        style: AppTextStyles.label,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (servicesProv.isLoading)
                      const SkeletonCardList(
                        itemCount: 3,
                        padding: EdgeInsets.zero,
                      )
                    else if (servicesProv.errorMessage != null)
                      EmptyState(
                        isError: true,
                        icon: Icons.error_outline,
                        title: 'Unable to load services',
                        message: servicesProv.errorMessage!,
                      )
                    else if (servicesProv.activeServices.isEmpty)
                      const EmptyState(
                        icon: Icons.local_laundry_service_outlined,
                        svgIcon: 'empty_orders',
                        title: 'No services available yet',
                        message:
                            'DC Laundry is setting up its service catalog.',
                      )
                    else
                      ...servicesProv.activeServices.asMap().entries.map((
                        entry,
                      ) {
                        final service = entry.value;
                        return StaggeredEntrance(
                          index: entry.key,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _HomeServiceCard(
                              service: service,
                              onTap: () => _startBooking(service),
                            ),
                          ),
                        );
                      }),
                    const SizedBox(height: AppSpacing.sm),
                    _FreePickupBanner(deliveryFee: servicesProv.deliveryFee),
                    const SizedBox(height: AppSpacing.base),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColoredBox(
            color: AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base,
                vertical: AppSpacing.sm,
              ),
              child: PrimaryButton(
                label: 'Book a Pickup',
                icon: Icons.local_shipping_outlined,
                onPressed: () => _startBooking(),
              ),
            ),
          ),
          NavigationBar(
            selectedIndex: _navIndex,
            onDestinationSelected: _onNavigationItemTapped,
            destinations: const [
              NavigationDestination(
                icon: AppSvgIcon(
                  'nav_home',
                  size: 22,
                  color: AppColors.textMuted,
                ),
                selectedIcon: AppSvgIcon(
                  'nav_home',
                  size: 22,
                  color: AppColors.cobalt,
                ),
                label: 'Home',
              ),
              NavigationDestination(
                icon: AppSvgIcon(
                  'nav_orders',
                  size: 22,
                  color: AppColors.textMuted,
                ),
                selectedIcon: AppSvgIcon(
                  'nav_orders',
                  size: 22,
                  color: AppColors.cobalt,
                ),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: AppSvgIcon(
                  'nav_profile',
                  size: 22,
                  color: AppColors.textMuted,
                ),
                selectedIcon: AppSvgIcon(
                  'nav_profile',
                  size: 22,
                  color: AppColors.cobalt,
                ),
                label: 'Profile',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _greetingForHour(int hour) {
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

class _HomeHeroHeader extends StatelessWidget {
  final String greeting;
  final String firstName;

  const _HomeHeroHeader({required this.greeting, required this.firstName});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('home-hero'),
      width: double.infinity,
      child: Container(
        width: double.infinity,
        height: 220,
        decoration: const BoxDecoration(
          gradient: AppGradients.brand,
          borderRadius: AppRadius.heroBottom,
        ),
        child: Stack(
          children: [
            const Positioned.fill(
              child: ClipRect(
                child: CustomPaint(painter: _HeroBubblePainter()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xxl,
                AppSpacing.xl,
                AppSpacing.xxl,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$greeting, $firstName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.display.copyWith(
                      color: Colors.white,
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'DC Laundry • Tulunan',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white.withAlpha(238),
                    ),
                  ),
                  if (AppConfig.showStudentTag &&
                      AppConfig.studentName.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(28),
                        borderRadius: AppRadius.tagAll,
                        border: Border.all(color: Colors.white.withAlpha(52)),
                      ),
                      child: Text(
                        'Student · ${AppConfig.studentName}',
                        style: AppTextStyles.label.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBubblePainter extends CustomPainter {
  const _HeroBubblePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = Colors.white.withAlpha(28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final bubblePaint = Paint()
      ..color = AppColors.aqua.withAlpha(35)
      ..style = PaintingStyle.fill;
    final center = Offset(size.width * 0.88, size.height * 0.78);

    for (final radius in [22.0, 40.0, 58.0]) {
      canvas.drawCircle(center, radius, ringPaint);
    }
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.3),
      5,
      bubblePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.94, size.height * 0.2),
      3,
      bubblePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.64, size.height * 0.76),
      3.5,
      bubblePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroBubblePainter oldDelegate) => false;
}

class _HomeActiveOrderCard extends StatelessWidget {
  final LaundryOrder order;
  final VoidCallback onViewAll;
  final VoidCallback onTrack;

  const _HomeActiveOrderCard({
    required this.order,
    required this.onViewAll,
    required this.onTrack,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = StatusChip.getStatusColor(order.status);

    return AppCard(
      key: const ValueKey('home-active-order-card'),
      padding: EdgeInsets.zero,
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Active order', style: AppTextStyles.label),
                    StatusChip(status: order.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.orderNo,
                      style: AppTextStyles.figure.copyWith(
                        color: AppColors.cobalt,
                      ),
                    ),
                    TextButton(
                      onPressed: onViewAll,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('View all'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${order.serviceName} · ${order.effectiveQuantity.toStringAsFixed(1)} ${order.serviceUnit}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Pickup: ${Formatters.dateTime(order.scheduledAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: AppSpacing.md),
                _MiniOrderProgress(status: order.status),
                const LaundryTicketDivider(verticalPadding: AppSpacing.sm),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.isEstimated ? 'Estimated' : 'Final total',
                          style: AppTextStyles.label,
                        ),
                        Text(
                          Formatters.peso(order.total),
                          style: AppTextStyles.figure,
                        ),
                      ],
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.md),
                        child: PrimaryButton(
                          label: 'Track Order',
                          icon: Icons.track_changes,
                          onPressed: onTrack,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            child: Container(
              width: AppSpacing.xs,
              decoration: BoxDecoration(
                color: statusColor,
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

class _MiniOrderProgress extends StatelessWidget {
  final OrderStatus status;

  const _MiniOrderProgress({required this.status});

  @override
  Widget build(BuildContext context) {
    final currentStep = status.stepIndex;
    return Semantics(
      label: 'Order progress: ${currentStep + 1} of 5 stages, ${status.label}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(OrderStatus.values.length, (index) {
                final color = index < currentStep
                    ? AppColors.cobalt
                    : index == currentStep
                    ? StatusChip.getStatusColor(status)
                    : AppColors.border;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == OrderStatus.values.length - 1
                          ? 0
                          : AppSpacing.xs,
                    ),
                    child: Container(
                      key: ValueKey(
                        'home-status-progress-${OrderStatus.values[index].name}',
                      ),
                      height: AppSpacing.xs,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: AppRadius.tagAll,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${status.label} · Step ${currentStep + 1} of 5',
              style: AppTextStyles.label,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeServiceCard extends StatelessWidget {
  final LaundryService service;
  final VoidCallback onTap;

  const _HomeServiceCard({required this.service, required this.onTap});

  int get _illustrationVariant {
    switch (service.iconKey) {
      case 'iron':
        return 2;
      case 'dry_cleaning':
        return 1;
      default:
        return 0;
    }
  }

  Color get _tileColor {
    switch (_illustrationVariant) {
      case 1:
        return AppColors.aquaTint;
      case 2:
        return const Color(0xFFF0F4FA);
      default:
        return AppColors.cobaltTint;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _tileColor,
                  borderRadius: AppRadius.controlAll,
                ),
                child: CustomPaint(
                  painter: _ServiceIllustrationPainter(
                    variant: _illustrationVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(service.name, style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.aquaTint,
                borderRadius: AppRadius.tagAll,
              ),
              child: Text(
                '${Formatters.peso(service.rate)} per ${service.unitLabel}',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceIllustrationPainter extends CustomPainter {
  final int variant;

  const _ServiceIllustrationPainter({required this.variant});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    final outline = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cobaltFill = Paint()
      ..color = AppColors.cobalt.withAlpha(45)
      ..style = PaintingStyle.fill;
    final aquaFill = Paint()
      ..color = AppColors.aqua.withAlpha(80)
      ..style = PaintingStyle.fill;
    final whiteFill = Paint()
      ..color = Colors.white.withAlpha(220)
      ..style = PaintingStyle.fill;

    if (variant == 0) {
      final body = RRect.fromRectAndRadius(
        const Rect.fromLTWH(13, 9, 38, 46),
        const Radius.circular(7),
      );
      canvas.drawRRect(body, whiteFill);
      canvas.drawRRect(body, outline);
      canvas.drawLine(const Offset(14, 20), const Offset(50, 20), outline);
      canvas.drawCircle(
        const Offset(20, 15),
        1.5,
        Paint()..color = AppColors.aqua,
      );
      canvas.drawCircle(
        const Offset(26, 15),
        1.5,
        Paint()..color = AppColors.cobalt,
      );
      canvas.drawCircle(const Offset(32, 38), 11, aquaFill);
      canvas.drawCircle(const Offset(32, 38), 11, outline);
      canvas.drawCircle(const Offset(32, 38), 5.5, cobaltFill);
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(32, 38), radius: 5.5),
        3.5,
        2.4,
        false,
        outline,
      );
    } else if (variant == 1) {
      final basket = Path()
        ..moveTo(13, 25)
        ..lineTo(51, 25)
        ..lineTo(46, 51)
        ..quadraticBezierTo(32, 56, 18, 51)
        ..close();
      canvas.drawArc(
        const Rect.fromLTWH(18, 10, 28, 28),
        3.2,
        3.0,
        false,
        outline,
      );
      canvas.drawPath(basket, aquaFill);
      canvas.drawPath(basket, outline);
      canvas.drawLine(const Offset(19, 34), const Offset(45, 34), outline);
      canvas.drawLine(const Offset(21, 42), const Offset(43, 42), outline);
      canvas.drawLine(const Offset(27, 35), const Offset(28, 49), outline);
      canvas.drawLine(const Offset(37, 35), const Offset(36, 49), outline);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(21, 20, 10, 7),
          const Radius.circular(3),
        ),
        whiteFill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(31, 18, 12, 9),
          const Radius.circular(3),
        ),
        cobaltFill,
      );
    } else {
      final topTowel = RRect.fromRectAndRadius(
        const Rect.fromLTWH(17, 12, 30, 13),
        const Radius.circular(4),
      );
      final middleTowel = RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 26, 40, 13),
        const Radius.circular(4),
      );
      final lowerTowel = RRect.fromRectAndRadius(
        const Rect.fromLTWH(17, 40, 30, 12),
        const Radius.circular(4),
      );
      canvas.drawRRect(topTowel, aquaFill);
      canvas.drawRRect(topTowel, outline);
      canvas.drawRRect(middleTowel, whiteFill);
      canvas.drawRRect(middleTowel, outline);
      canvas.drawRRect(lowerTowel, cobaltFill);
      canvas.drawRRect(lowerTowel, outline);
      canvas.drawLine(const Offset(24, 18), const Offset(40, 18), outline);
      canvas.drawLine(const Offset(20, 32), const Offset(43, 32), outline);
      canvas.drawLine(const Offset(24, 46), const Offset(40, 46), outline);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ServiceIllustrationPainter oldDelegate) =>
      oldDelegate.variant != variant;
}

class _FreePickupBanner extends StatelessWidget {
  final double deliveryFee;

  const _FreePickupBanner({required this.deliveryFee});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: AppColors.aquaTint,
      borderColor: AppColors.aqua.withAlpha(90),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.controlAll,
            ),
            child: const Icon(
              Icons.delivery_dining_rounded,
              size: 24,
              color: AppColors.cobalt,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Free Home Pickup in Tulunan',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Standard return delivery fee is ${Formatters.peso(deliveryFee)}.',
                  style: AppTextStyles.label,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
