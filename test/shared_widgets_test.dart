import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/models/laundry_order.dart';
import 'package:washnow/features/shared/shared.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: WashNowTheme.lightTheme,
      home: Scaffold(body: child),
    );
  }

  testWidgets('Shared design system widgets render cleanly', (tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      wrap(
        ListView(
          children: [
            SectionHeader(
              title: 'Active Order',
              subtitle: '1 in progress',
              actionLabel: 'View all',
              onAction: () => tapped = true,
            ),
            AppCard(
              selected: true,
              onTap: () => tapped = true,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StatusChip(status: OrderStatus.washing),
                  LaundryTicketDivider(),
                  Text('WN-0001', style: AppTextStyles.figure),
                ],
              ),
            ),
            PrimaryButton(
              label: 'Continue',
              onPressed: () => tapped = true,
            ),
            const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'No orders yet',
              message: 'Book a pickup to get started.',
            ),
            const SkeletonCardList(itemCount: 2),
          ],
        ),
      ),
    );

    expect(find.text('Active Order'), findsOneWidget);
    expect(find.text('Washing'), findsOneWidget);
    expect(find.text('WN-0001'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('No orders yet'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    expect(tapped, isTrue);
  });

  testWidgets('WashNowLogo renders asset and graceful fallback when missing',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          children: [
            WashNowLogo(size: 64),
            WashNowLogo(size: 64, assetPath: 'assets/branding/missing.png'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WashNowLogo), findsNWidgets(2));
    expect(find.byIcon(Icons.local_laundry_service_rounded), findsOneWidget);
  });
}
