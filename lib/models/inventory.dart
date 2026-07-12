import 'package:uuid/uuid.dart';

class InventoryItem {
  final String id;
  final String articleId;
  final double quantity;
  final String unit;
  final double minThreshold;
  final DateTime updatedAt;

  InventoryItem({
    String? id,
    required this.articleId,
    required this.quantity,
    required this.unit,
    required this.minThreshold,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        updatedAt = updatedAt ?? DateTime.now();

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] as String,
      articleId: json['article_id'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      minThreshold: (json['min_threshold'] as num).toDouble(),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'article_id': articleId,
      'quantity': quantity,
      'unit': unit,
      'min_threshold': minThreshold,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  InventoryItem copyWith({
    double? quantity,
    double? minThreshold,
    String? unit,
  }) {
    return InventoryItem(
      id: id,
      articleId: articleId,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minThreshold: minThreshold ?? this.minThreshold,
      updatedAt: DateTime.now(),
    );
  }

  bool get isLowStock => quantity <= minThreshold;
  
  double get stockPercentage {
    if (minThreshold == 0) return 100;
    return (quantity / minThreshold * 100).clamp(0, 100);
  }
}