import 'package:uuid/uuid.dart';

class InventoryItem {
  final String id;
  final String articleId;
  final double quantity;
  final String unit;
  final double minThreshold;
  final String? articleName;
  final DateTime updatedAt;

  InventoryItem({
    String? id,
    required this.articleId,
    required this.quantity,
    required this.unit,
    required this.minThreshold,
    this.articleName,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        updatedAt = updatedAt ?? DateTime.now();

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    String? name;
    if (json['articles'] != null) {
      if (json['articles'] is Map) {
        name = json['articles']['name'] as String?;
      } else if (json['articles'] is List && (json['articles'] as List).isNotEmpty) {
        name = json['articles'][0]['name'] as String?;
      }
    }
    return InventoryItem(
      id: json['id'] as String,
      articleId: json['article_id'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String? ?? 'pcs',
      minThreshold: (json['min_threshold'] as num?)?.toDouble() ?? 0.0,
      articleName: name,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : DateTime.now(),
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
    String? articleName,
  }) {
    return InventoryItem(
      id: id,
      articleId: articleId,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minThreshold: minThreshold ?? this.minThreshold,
      articleName: articleName ?? this.articleName,
      updatedAt: DateTime.now(),
    );
  }

  bool get isLowStock => quantity <= minThreshold;
  
  double get stockPercentage {
    if (minThreshold == 0) return 100;
    return (quantity / minThreshold * 100).clamp(0, 100);
  }
}
