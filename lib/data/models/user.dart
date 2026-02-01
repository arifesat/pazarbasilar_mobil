/// User model representing a system user
class User {
  final int id;
  final String username;
  final String fullName;
  final int role;
  final String roleDisplayName;
  final bool isActive;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    required this.roleDisplayName,
    required this.isActive,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['Id'] ?? json['id'] ?? 0,
      username: json['Username'] ?? json['username'] ?? '',
      fullName: json['FullName'] ?? json['fullName'] ?? '',
      role: json['Role'] ?? json['role'] ?? 0,
      roleDisplayName: json['RoleDisplayName'] ?? json['roleDisplayName'] ?? '',
      isActive: json['IsActive'] ?? json['isActive'] ?? false,
      createdAt: DateTime.tryParse(
              json['CreatedAt'] ?? json['createdAt'] ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'Username': username,
      'FullName': fullName,
      'Role': role,
      'RoleDisplayName': roleDisplayName,
      'IsActive': isActive,
      'CreatedAt': createdAt.toIso8601String(),
    };
  }

  /// Check if user is admin
  bool get isAdmin => role == 0;

  /// Check if user is depot staff
  bool get isDepotStaff => role == 1;

  /// Check if user is production staff
  bool get isProductionStaff => role == 2;

  @override
  String toString() => 'User(id: $id, username: $username, role: $roleDisplayName)';
}
