enum UserRoleType { 
  administrator, 
  agent, 
  tenant 
}

class UserRole {
  final String id;
  final String userId;
  final UserRoleType roleType;
  final DateTime assignedAt;
  final String assignedBy;

  UserRole({
    required this.id,
    required this.userId,
    required this.roleType,
    required this.assignedAt,
    required this.assignedBy,
  });

  factory UserRole.fromJson(Map<String, dynamic> json) {
    return UserRole(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      roleType: UserRoleType.values.firstWhere(
        (e) => e.toString() == 'UserRoleType.${json['role_type']}',
        orElse: () => UserRoleType.agent,
      ),
      assignedAt: DateTime.parse(json['assigned_at'] ?? DateTime.now().toIso8601String()),
      assignedBy: json['assigned_by'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'role_type': roleType.toString().split('.').last,
      'assigned_at': assignedAt.toIso8601String(),
      'assigned_by': assignedBy,
    };
  }

  @override
  String toString() {
    return 'UserRole(id: $id, userId: $userId, roleType: $roleType, assignedAt: $assignedAt, assignedBy: $assignedBy)';
  }
}