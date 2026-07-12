import 'package:uuid/uuid.dart';

class BeanBag {
  final String id;
  final String employeeId;
  final String shiftId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int expectedYield;
  final int coffeeCount;
  final bool flagged;

  BeanBag({
    String? id,
    required this.employeeId,
    required this.shiftId,
    DateTime? startedAt,
    this.endedAt,
    required this.expectedYield,
    this.coffeeCount = 0,
    this.flagged = false,
  })  : id = id ?? const Uuid().v4(),
        startedAt = startedAt ?? DateTime.now();

  factory BeanBag.fromJson(Map<String, dynamic> json) {
    return BeanBag(
      id: json['id'] as String,
      employeeId: json['employee_id'] as String,
      shiftId: json['shift_id'] as String,
      startedAt: DateTime.parse(json['started_at'] as String),
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'] as String)
          : null,
      expectedYield: json['expected_yield'] as int,
      coffeeCount: json['coffee_count'] as int? ?? 0,
      flagged: json['flagged'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'shift_id': shiftId,
      'started_at': startedAt.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
      'expected_yield': expectedYield,
      'coffee_count': coffeeCount,
      'flagged': flagged,
    };
  }

  BeanBag copyWith({
    DateTime? endedAt,
    int? coffeeCount,
    bool? flagged,
  }) {
    return BeanBag(
      id: id,
      employeeId: employeeId,
      shiftId: shiftId,
      startedAt: startedAt,
      endedAt: endedAt ?? this.endedAt,
      expectedYield: expectedYield,
      coffeeCount: coffeeCount ?? this.coffeeCount,
      flagged: flagged ?? this.flagged,
    );
  }

  bool get isActive => endedAt == null;
  
  double get yieldPercentage {
    if (expectedYield == 0) return 0;
    return (coffeeCount / expectedYield) * 100;
  }
  
  String get statusDisplay {
    if (isActive) return 'Active';
    if (flagged) return 'Flagged';
    return 'Completed';
  }
}