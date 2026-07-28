import 'package:uuid/uuid.dart';

enum EmployeeRole {
  admin,
  worker,
}

class Employee {
  final String id;
  final String name;
  final EmployeeRole role;
  final String pin;
  final bool active;
  final double defaultOpeningFloat;
  final double defaultOpeningCash;
  final String? username;
  final String? passwordHash;

  Employee({
    String? id,
    required this.name,
    required this.role,
    String? pin,
    String? pinHash,
    this.active = true,
    this.defaultOpeningFloat = 0.0,
    this.defaultOpeningCash = 0.0,
    this.username,
    this.passwordHash,
  })  : id = id ?? const Uuid().v4(),
        pin = pin ?? pinHash ?? '';

  String get pinHash => pin;

  factory Employee.fromJson(Map<String, dynamic> json) {
    final rawPin = json['pin'] ?? json['pin_hash'] ?? '';
    return Employee(
      id: json['id'] as String,
      name: json['name'] as String,
      role: _parseRole(json['role'] as String),
      pin: rawPin as String,
      active: json['active'] as bool? ?? true,
      defaultOpeningFloat: (json['default_opening_float'] as num?)?.toDouble() ?? 0.0,
      defaultOpeningCash: (json['default_opening_cash'] as num?)?.toDouble() ?? 0.0,
      username: json['username'] as String?,
      passwordHash: json['password_hash'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role.name,
      'pin': pin,
      'active': active,
      'default_opening_float': defaultOpeningFloat,
      'default_opening_cash': defaultOpeningCash,
      'username': username,
      'password_hash': passwordHash,
    };
  }

  Employee copyWith({
    String? name,
    EmployeeRole? role,
    String? pinHash,
    String? pin,
    bool? active,
    double? defaultOpeningFloat,
    double? defaultOpeningCash,
    String? username,
    String? passwordHash,
  }) {
    return Employee(
      id: id,
      name: name ?? this.name,
      role: role ?? this.role,
      pin: pin ?? pinHash ?? this.pin,
      active: active ?? this.active,
      defaultOpeningFloat: defaultOpeningFloat ?? this.defaultOpeningFloat,
      defaultOpeningCash: defaultOpeningCash ?? this.defaultOpeningCash,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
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
