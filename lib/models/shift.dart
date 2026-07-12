import 'package:uuid/uuid.dart';

class Shift {
  final String id;
  final String employeeId;
  final DateTime openedAt;
  final DateTime? closedAt;
  final double openingCash;
  final double? closingCash;

  Shift({
    String? id,
    required this.employeeId,
    DateTime? openedAt,
    this.closedAt,
    required this.openingCash,
    this.closingCash,
  })  : id = id ?? const Uuid().v4(),
        openedAt = openedAt ?? DateTime.now();

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      openedAt: DateTime.parse(json['opened_at'] as String),
      closedAt: json['closed_at'] != null
          ? DateTime.parse(json['closed_at'] as String)
          : null,
      openingCash: (json['opening_cash'] as num).toDouble(),
      closingCash: (json['closing_cash'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'opened_at': openedAt.toIso8601String(),
      'closed_at': closedAt?.toIso8601String(),
      'opening_cash': openingCash,
      'closing_cash': closingCash,
    };
  }

  Shift copyWith({
    DateTime? closedAt,
    double? closingCash,
  }) {
    return Shift(
      id: id,
      employeeId: employeeId,
      openedAt: openedAt,
      closedAt: closedAt ?? this.closedAt,
      openingCash: openingCash,
      closingCash: closingCash ?? this.closingCash,
    );
  }

  bool get isOpen => closedAt == null;
  
  String get statusDisplay => isOpen ? 'Open' : 'Closed';
}