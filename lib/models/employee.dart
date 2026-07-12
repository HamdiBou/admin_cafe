import 'package:uuid/uuid.dart';

enum EmployeeRole {
  admin,
  worker,
}

class Employee {
  final String id;
  final String name;
  final EmployeeRole role;
  final String pinHash;
  final bool active;
  final double defaultOpeningCash;
  final DateTime createdAt;
  final DateTime updatedAt;

  Employee({
    String? id,
    required this.name,
    required this.role,
    required this.pinHash,
    this.active = true,
    this.defaultOpeningCash = 0.0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as String,
      name: json['name'] as String,
      role: _parseRole(json['role'] as String),
      pinHash: json['pin_hash'] as String,
      active: json['active'] as bool? ?? true,
      defaultOpeningCash: (json['default_opening_cash'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role.name,
      'pin_hash': pinHash,
      'active': active,
      'default_opening_cash': defaultOpeningCash,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Employee copyWith({
    String? name,
    EmployeeRole? role,
    String? pinHash,
    bool? active,
    double? defaultOpeningCash,
  }) {
    return Employee(
      id: id,
      name: name ?? this.name,
      role: role ?? this.role,
      pinHash: pinHash ?? this.pinHash,
      active: active ?? this.active,
      defaultOpeningCash: defaultOpeningCash ?? this.defaultOpeningCash,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  static EmployeeRole _parseRole(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return EmployeeRole.admin;
      case 'worker':
        return EmployeeRole.worker;
      default:
        return EmployeeRole.worker;
    }
  }

  String get roleDisplayName {
    switch (role) {
      case EmployeeRole.admin:
        return 'Admin';
      case EmployeeRole.worker:
        return 'Worker';
    }
  }
}