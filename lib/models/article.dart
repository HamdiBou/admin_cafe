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
  final ArticleCategory category;
  final bool requiresCoffee;
  final bool active;
  final DateTime createdAt;
  final DateTime updatedAt;

  Article({
    String? id,
    required this.name,
    required this.price,
    required this.category,
    this.requiresCoffee = false,
    this.active = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      category: _parseCategory(json['category'] as String?),
      requiresCoffee: json['requires_coffee'] as bool? ?? false,
      active: json['active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'category': category.name,
      'requires_coffee': requiresCoffee,
      'active': active,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Article copyWith({
    String? name,
    double? price,
    ArticleCategory? category,
    bool? requiresCoffee,
    bool? active,
  }) {
    return Article(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      requiresCoffee: requiresCoffee ?? this.requiresCoffee,
      active: active ?? this.active,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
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