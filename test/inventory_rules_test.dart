import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/data/models/models.dart';
import 'package:washnow/data/repositories/fake_inventory_repository.dart';
import 'package:washnow/data/services/inventory_rules.dart';

void main() {
  group('InventoryRules.stockStatus', () {
    InventoryItem makeItem(double stock, {double reorder = 500}) {
      return InventoryItem(
        id: 'item-1',
        name: 'Liquid Detergent',
        category: InventoryCategory.detergent,
        unit: InventoryUnit.ml,
        currentStock: stock,
        reorderLevel: reorder,
        createdAt: DateTime(2026, 12, 1),
      );
    }

    test('returns Out when stock is 0 or negative', () {
      expect(InventoryRules.stockStatus(makeItem(0)), StockStatus.out);
      expect(InventoryRules.stockStatus(makeItem(-120)), StockStatus.out);
    });

    test('returns Low when stock is positive and <= reorderLevel', () {
      expect(InventoryRules.stockStatus(makeItem(500)), StockStatus.low);
      expect(InventoryRules.stockStatus(makeItem(250)), StockStatus.low);
    });

    test('returns OK when stock is above reorderLevel', () {
      expect(InventoryRules.stockStatus(makeItem(501)), StockStatus.ok);
    });
  });

  group('InventoryRules.consumptionForOrder', () {
    test('calculates perServiceUnit and perOrder consumption', () {
      const consumables = [
        ServiceConsumable(
          itemId: 'detergent',
          quantity: 30,
          basis: ConsumableBasis.perServiceUnit,
        ),
        ServiceConsumable(
          itemId: 'bag',
          quantity: 1,
          basis: ConsumableBasis.perOrder,
        ),
      ];

      final usage = InventoryRules.consumptionForOrder(
        consumables: consumables,
        effectiveQuantity: 4.5,
      );

      expect(usage['detergent'], 135.0);
      expect(usage['bag'], 1.0);
    });

    test('estimates supply cost when unitCost is provided', () {
      final items = {
        'detergent': InventoryItem(
          id: 'detergent',
          name: 'Detergent',
          category: InventoryCategory.detergent,
          unit: InventoryUnit.ml,
          currentStock: 1000,
          reorderLevel: 200,
          unitCost: 0.25,
          createdAt: DateTime(2026, 12, 1),
        ),
        'bag': InventoryItem(
          id: 'bag',
          name: 'Laundry Bag',
          category: InventoryCategory.packaging,
          unit: InventoryUnit.pcs,
          currentStock: 50,
          reorderLevel: 10,
          unitCost: 5.0,
          createdAt: DateTime(2026, 12, 1),
        ),
      };

      const consumables = [
        ServiceConsumable(
          itemId: 'detergent',
          quantity: 40,
          basis: ConsumableBasis.perServiceUnit,
        ),
        ServiceConsumable(
          itemId: 'bag',
          quantity: 1,
          basis: ConsumableBasis.perOrder,
        ),
      ];

      final cost = InventoryRules.estimatedSupplyCost(
        consumables: consumables,
        itemsById: items,
        effectiveQuantity: 2.0,
      );
      // 40 * 2 * 0.25 = 20.0 + 1 * 5.0 = 25.0
      expect(cost, 25.0);
    });
  });

  group('FakeInventoryRepository transactions', () {
    test('restockItem updates currentStock and records movement', () async {
      final repo = FakeInventoryRepository(
        initialItems: [
          InventoryItem(
            id: 'det-1',
            name: 'Powder Detergent',
            category: InventoryCategory.detergent,
            unit: InventoryUnit.g,
            currentStock: 100,
            reorderLevel: 200,
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
      );
      addTearDown(repo.dispose);

      await repo.restockItem(
        itemId: 'det-1',
        quantity: 500,
        createdBy: 'admin-1',
        note: 'Supplier delivery',
      );

      final item = await repo.watchItem('det-1').first;
      final movements = await repo.watchMovements('det-1').first;

      expect(item?.currentStock, 600);
      expect(movements.length, 1);
      expect(movements.first.type, StockMovementType.restock);
      expect(movements.first.quantityChange, 500);
    });

    test('adjustItem requires a non-empty note and updates stock', () async {
      final repo = FakeInventoryRepository(
        initialItems: [
          InventoryItem(
            id: 'fab-1',
            name: 'FabCon',
            category: InventoryCategory.fabricConditioner,
            unit: InventoryUnit.ml,
            currentStock: 300,
            reorderLevel: 100,
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
      );
      addTearDown(repo.dispose);

      await expectLater(
        repo.adjustItem(
          itemId: 'fab-1',
          quantityChange: -50,
          type: StockMovementType.waste,
          createdBy: 'admin-1',
          note: '   ',
        ),
        throwsArgumentError,
      );

      await repo.adjustItem(
        itemId: 'fab-1',
        quantityChange: -50,
        type: StockMovementType.waste,
        createdBy: 'admin-1',
        note: 'Spilled bottle',
      );

      final item = await repo.watchItem('fab-1').first;
      final movements = await repo.watchMovements('fab-1').first;
      expect(item?.currentStock, 250);
      expect(movements.first.type, StockMovementType.waste);
      expect(movements.first.quantityChange, -50);
    });
  });
}
