import 'package:uuid/uuid.dart';

enum ArticleCategory {
  coffee,
  food,
  beverage,
  other,
}

class Article {
  final String id;
  final String name;
  final double price;
  final double cost;
  final ArticleCategory category;
  final bool requiresCoffee;
  final bool active;
  final int expectedYield;

  Article({
    String? id,
    required this.name,
    required this.price,
    required this.cost,
    required this.category,
    this.requiresCoffee = false,
    this.active = true,
    this.expectedYield = 60,
  }) : id = id ?? const Uuid().v4();

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      cost: (json['cost'] as num?)?.toDouble() ?? 0.0,
      category: _parseCategory(json['category'] as String?),
      requiresCoffee: json['requires_coffee'] as bool? ?? false,
      active: json['active'] as bool? ?? true,
      expectedYield: json['expected_yield'] as int? ?? 60,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'cost': cost,
      'category': category.name,
      'requires_coffee': requiresCoffee,
      'active': active,
      'expected_yield': expectedYield,
    };
  }

  Article copyWith({
    String? name,
    double? price,
    double? cost,
    ArticleCategory? category,
    bool? requiresCoffee,
    bool? active,
    int? expectedYield,
  }) {
    return Article(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      category: category ?? this.category,
      requiresCoffee: requiresCoffee ?? this.requiresCoffee,
      active: active ?? this.active,
      expectedYield: expectedYield ?? this.expectedYield,
    );
  }

  static ArticleCategory _parseCategory(String? category) {
    switch (category?.toLowerCase()) {
      case 'coffee':
        return ArticleCategory.coffee;
      case 'food':
        return ArticleCategory.food;
      case 'beverage':
        return ArticleCategory.beverage;
      default:
        return ArticleCategory.other;
    }
  }

  String get categoryDisplayName {
    switch (category) {
      case ArticleCategory.coffee:
        return 'Coffee';
      case ArticleCategory.food:
        return 'Food';
      case ArticleCategory.beverage:
        return 'Beverage';
      case ArticleCategory.other:
        return 'Other';
    }
  }
}
