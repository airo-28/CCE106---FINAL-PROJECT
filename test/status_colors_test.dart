import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/core/theme.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/features/shared/app_svg_icon.dart';
import 'package:washnow/features/shared/status_chip.dart';

void main() {
  const expectedColors = <OrderStatus, Color>{
    OrderStatus.orderPlaced: AppColors.statusOrderPlaced,
    OrderStatus.pickedUp: AppColors.statusPickedUp,
    OrderStatus.washing: AppColors.statusWashing,
    OrderStatus.readyForDelivery: AppColors.statusReadyForDelivery,
    OrderStatus.completed: AppColors.statusCompleted,
  };
  const expectedTextColors = <OrderStatus, Color>{
    OrderStatus.orderPlaced: AppColors.statusOrderPlacedText,
    OrderStatus.pickedUp: AppColors.statusPickedUpText,
    OrderStatus.washing: AppColors.statusWashingText,
    OrderStatus.readyForDelivery: AppColors.statusReadyForDeliveryText,
    OrderStatus.completed: AppColors.statusCompletedText,
  };

  test('status tokens separate vivid fills from high-contrast chip text', () {
    final seenColors = <Color>{};
    for (final status in OrderStatus.values) {
      final color = StatusChip.getStatusColor(status);
      final textColor = StatusChip.getStatusTextColor(status);
      expect(color, expectedColors[status]);
      expect(textColor, expectedTextColors[status]);
      expect(color, isNot(textColor));
      expect(
        seenColors.add(color),
        isTrue,
        reason: '$status has a unique vivid color',
      );

      final chipSurface = Color.alphaBlend(color.withAlpha(22), Colors.white);
      expect(
        _contrastRatio(textColor, chipSurface),
        greaterThanOrEqualTo(4.5),
        reason: '$status chip text should meet WCAG AA contrast',
      );
    }
  });

  testWidgets('status chips retain an icon and label for every status', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: [
              StatusChip(status: OrderStatus.orderPlaced),
              StatusChip(status: OrderStatus.pickedUp),
              StatusChip(status: OrderStatus.washing),
              StatusChip(status: OrderStatus.readyForDelivery),
              StatusChip(status: OrderStatus.completed),
            ],
          ),
        ),
      ),
    );

    final statusIcons = tester.widgetList<AppSvgIcon>(find.byType(AppSvgIcon));
    for (final (index, status) in OrderStatus.values.indexed) {
      expect(find.text(status.label), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(status.label)).style?.color,
        StatusChip.getStatusTextColor(status),
      );
      expect(
        statusIcons.elementAt(index).color,
        StatusChip.getStatusColor(status),
      );
    }
    expect(statusIcons.length, OrderStatus.values.length);
  });
}

double _contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = _relativeLuminance(foreground);
  final backgroundLuminance = _relativeLuminance(background);
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}

double _relativeLuminance(Color color) {
  double linearize(int channel) {
    final value = channel / 255;
    return value <= 0.04045
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * linearize(color.red) +
      0.7152 * linearize(color.green) +
      0.0722 * linearize(color.blue);
}
