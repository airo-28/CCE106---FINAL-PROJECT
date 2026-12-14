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

  test('status tokens are distinct and meet chip text contrast', () {
    final seenColors = <Color>{};
    for (final entry in expectedColors.entries) {
      final color = StatusChip.getStatusColor(entry.key);
      expect(color, entry.value);
      expect(
        seenColors.add(color),
        isTrue,
        reason: '${entry.key} has a unique color',
      );

      final chipSurface = Color.alphaBlend(color.withAlpha(22), Colors.white);
      expect(
        _contrastRatio(color, chipSurface),
        greaterThanOrEqualTo(4.5),
        reason: '${entry.key} chip text should meet WCAG AA contrast',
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

    for (final status in OrderStatus.values) {
      expect(find.text(status.label), findsOneWidget);
    }
    expect(find.byType(AppSvgIcon), findsNWidgets(OrderStatus.values.length));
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
