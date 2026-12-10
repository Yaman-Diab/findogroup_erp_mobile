import 'package:equatable/equatable.dart';

/// The signed-in account, as in the `user` object of `POST /auth/token` /
/// `GET /me` (DATA_MODELS.md §4.3). `employee` is null for accounts that are
/// not linked to an employee profile.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.code,
    required this.name,
    required this.email,
    required this.role,
    required this.roleLabel,
    this.employee,
  });

  final String id;
  final String code;
  final String name;
  final String email;
  final String role;
  final String roleLabel;
  final EmployeeRef? employee;

  /// First word of the name, for greetings.
  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? name : parts.first;
  }

  factory AuthUser.fromJson(Map<String, Object?> json) {
    final employee = json['employee'];
    return AuthUser(
      id: json['id']! as String,
      code: json['code']! as String,
      name: json['name']! as String,
      email: json['email']! as String,
      role: json['role']! as String,
      roleLabel: json['role_label']! as String,
      employee: employee is Map
          ? EmployeeRef.fromJson(employee.cast<String, Object?>())
          : null,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'email': email,
        'role': role,
        'role_label': roleLabel,
        'employee': employee?.toJson(),
      };

  @override
  List<Object?> get props => [id, code, name, email, role, roleLabel, employee];
}

/// `user.employee` — "me" for ownership filters, attendance and leave.
class EmployeeRef extends Equatable {
  const EmployeeRef({
    required this.id,
    required this.code,
    required this.name,
    required this.department,
  });

  final String id;
  final String code;
  final String name;
  final String? department;

  factory EmployeeRef.fromJson(Map<String, Object?> json) => EmployeeRef(
        id: json['id']! as String,
        code: json['code']! as String,
        name: json['name']! as String,
        department: json['department'] as String?,
      );

  Map<String, Object?> toJson() =>
      {'id': id, 'code': code, 'name': name, 'department': department};

  @override
  List<Object?> get props => [id, code, name, department];
}
