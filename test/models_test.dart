import 'package:flutter_test/flutter_test.dart';
import 'package:admin_cafe/models/article.dart';
import 'package:admin_cafe/models/employee.dart';
import 'package:admin_cafe/models/bean_bag.dart';
import 'package:admin_cafe/models/inventory.dart';

void main() {
  group('Article Model Tests', () {
    test('Can parse from JSON and convert to JSON', () {
      final json = {
        'id': 'test-article-id',
        'name': 'Matcha Latte',
        'price': 5.50,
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
      expect(article.category, ArticleCategory.beverage);
      expect(article.requiresCoffee, false);

      final outJson = article.toJson();
      expect(outJson['name'], 'Matcha Latte');
      expect(outJson['price'], 5.50);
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
}
