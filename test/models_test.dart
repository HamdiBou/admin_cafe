import 'package:flutter_test/flutter_test.dart';
import 'package:admin_cafe/models/article.dart';
import 'package:admin_cafe/models/employee.dart';
import 'package:admin_cafe/models/bean_bag.dart';
import 'package:admin_cafe/models/inventory.dart';
import 'package:admin_cafe/models/shift.dart';
import 'package:admin_cafe/models/order.dart';

void main() {
  group('Article Model Tests', () {
    test('Can parse from JSON and convert to JSON', () {
      final json = {
        'id': 'test-article-id',
        'name': 'Matcha Latte',
        'price': 5.50,
        'cost': 2.00,
        'category': 'beverage',
        'requires_coffee': false,
        'active': true,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final article = Article.fromJson(json);
      expect(article.id, 'test-article-id');
      expect(article.name, 'Matcha Latte');
      expect(article.price, 5.50);
      expect(article.cost, 2.00);
      expect(article.category, ArticleCategory.beverage);
      expect(article.requiresCoffee, false);

      final outJson = article.toJson();
      expect(outJson['name'], 'Matcha Latte');
      expect(outJson['price'], 5.50);
      expect(outJson['cost'], 2.00);
    });
  });

  group('BeanBag Model Tests', () {
    test('Yield percentage calculation is accurate', () {
      final bag = BeanBag(
        employeeId: 'employee-123',
        shiftId: 'shift-456',
        expectedYield: 60,
        coffeeCount: 45,
      );

      expect(bag.yieldPercentage, 75.0);
      expect(bag.isActive, true);
      expect(bag.statusDisplay, 'Active');

      final endedBag = bag.copyWith(endedAt: DateTime.now(), flagged: true);
      expect(endedBag.isActive, false);
      expect(endedBag.statusDisplay, 'Flagged');
    });
  });

  group('InventoryItem Model Tests', () {
    test('Low stock trigger works correctly', () {
      final itemHealthy = InventoryItem(
        articleId: 'art-789',
        quantity: 15.0,
        unit: 'kg',
        minThreshold: 10.0,
      );

      expect(itemHealthy.isLowStock, false);
      expect(itemHealthy.stockPercentage, 100.0);

      final itemLow = InventoryItem(
        articleId: 'art-789',
        quantity: 4.0,
        unit: 'kg',
        minThreshold: 10.0,
      );

      expect(itemLow.isLowStock, true);
      expect(itemLow.stockPercentage, 40.0);
    });
  });

  group('Shift Model Tests', () {
    test('Shift status, JSON serialization and copyWith work correctly', () {
      final shift = Shift(
        id: 'shift-abc',
        employeeId: 'emp-xyz',
        openingCash: 120.00,
      );

      expect(shift.id, 'shift-abc');
      expect(shift.employeeId, 'emp-xyz');
      expect(shift.openingCash, 120.00);
      expect(shift.isOpen, true);
      expect(shift.statusDisplay, 'Open');

      final closedShift = shift.copyWith(
        closedAt: DateTime.now(),
        closingCash: 250.50,
      );

      expect(closedShift.isOpen, false);
      expect(closedShift.statusDisplay, 'Closed');
      expect(closedShift.closingCash, 250.50);

      final json = closedShift.toJson();
      expect(json['id'], 'shift-abc');
      expect(json['opening_cash'], 120.00);
      expect(json['closing_cash'], 250.50);
    });
  });

  group('Order Model Tests', () {
    test('Order and OrderItem parsing and calculations work correctly', () {
      final order = Order(
        id: 'order-123',
        source: OrderSource.pos,
        total: 15.50,
        status: OrderStatus.completed,
        items: [
          OrderItem(
            id: 'item-1',
            orderId: 'order-123',
            articleName: 'Latte Large',
            unitPrice: 5.00,
            quantity: 2,
          ),
          OrderItem(
            id: 'item-2',
            orderId: 'order-123',
            articleName: 'Croissant',
            unitPrice: 5.50,
            quantity: 1,
          )
        ],
      );

      expect(order.id, 'order-123');
      expect(order.source, OrderSource.pos);
      expect(order.sourceDisplayName, 'POS');
      expect(order.statusDisplayName, 'Completed');
      expect(order.total, 15.50);
      expect(order.items.length, 2);
      expect(order.items[0].totalPrice, 10.00);
      expect(order.items[1].totalPrice, 5.50);
    });
  });
}
