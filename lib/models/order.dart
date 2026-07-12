import 'package:uuid/uuid.dart';

enum OrderSource {
  pos,
  clientApp,
}

enum OrderStatus {
  pending,
  completed,
  cancelled,
}

class Order {
  final String id;
  final String? shiftId;
  final String? employeeId;
  final OrderSource source;
  final DateTime createdAt;
  final double total;
  final OrderStatus status;
  final List<OrderItem> items;

  Order({
    String? id,
    this.shiftId,
    this.employeeId,
    required this.source,
    DateTime? createdAt,
    required this.total,
    this.status = OrderStatus.completed,
    this.items = const [],
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      shiftId: json['shift_id'] as String?,
      employeeId: json['employee_id'] as String?,
      source: _parseSource(json['source'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      total: (json['total'] as num).toDouble(),
      status: _parseStatus(json['status'] as String),
      items: (json['order_items'] as List<dynamic>?)
              ?.map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shift_id': shiftId,
      'employee_id': employeeId,
      'source': source.name,
      'created_at': createdAt.toIso8601String(),
      'total': total,
      'status': status.name,
    };
  }

  static OrderSource _parseSource(String source) {
    switch (source.toLowerCase()) {
      case 'pos':
        return OrderSource.pos;
      case 'client_app':
        return OrderSource.clientApp;
      default:
        return OrderSource.pos;
    }
  }

  static OrderStatus _parseStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return OrderStatus.pending;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.completed;
    }
  }

  String get sourceDisplayName {
    switch (source) {
      case OrderSource.pos:
        return 'POS';
      case OrderSource.clientApp:
        return 'Client App';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class OrderItem {
  final String id;
  final String orderId;
  final String? articleId;
  final String articleName;
  final double unitPrice;
  final int quantity;

  OrderItem({
    String? id,
    required this.orderId,
    this.articleId,
    required this.articleName,
    required this.unitPrice,
    required this.quantity,
  })  : id = id ?? const Uuid().v4();

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      articleId: json['article_id'] as String?,
      articleName: json['article_name'] as String,
      unitPrice: (json['unit_price'] as num).toDouble(),
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'article_id': articleId,
      'article_name': articleName,
      'unit_price': unitPrice,
      'quantity': quantity,
    };
  }

  double get totalPrice => unitPrice * quantity;
}