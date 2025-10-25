import 'package:fluttertelegram/app/models/user_role.dart';

class RoleUtils {
  /// 检查用户是否具有指定角色
  static bool hasRole(UserRoleType? userRole, UserRoleType requiredRole) {
    return userRole == requiredRole;
  }

  /// 检查用户是否至少具有指定角色之一
  static bool hasAnyRole(UserRoleType? userRole, List<UserRoleType> requiredRoles) {
    if (userRole == null) return false;
    return requiredRoles.contains(userRole);
  }

  /// 检查用户是否具有管理员权限
  static bool isAdmin(UserRoleType? userRole) {
    return userRole == UserRoleType.administrator;
  }

  /// 检查用户是否具有代理权限
  static bool isAgent(UserRoleType? userRole) {
    return userRole == UserRoleType.agent;
  }

  /// 检查用户是否具有租户权限
  static bool isTenant(UserRoleType? userRole) {
    return userRole == UserRoleType.tenant;
  }

  /// 检查用户是否可以管理物业
  static bool canManageProperties(UserRoleType? userRole) {
    return userRole == UserRoleType.administrator || userRole == UserRoleType.agent;
  }

  /// 检查用户是否可以管理租户
  static bool canManageTenants(UserRoleType? userRole) {
    return userRole == UserRoleType.administrator || userRole == UserRoleType.agent;
  }

  /// 检查用户是否可以记录支付
  static bool canRecordPayments(UserRoleType? userRole) {
    return userRole == UserRoleType.administrator || userRole == UserRoleType.agent;
  }

  /// 检查用户是否可以查看支付
  static bool canViewPayments(UserRoleType? userRole) {
    return userRole != null; // 所有角色都可以查看支付
  }

  /// 获取角色描述
  static String getRoleDescription(UserRoleType role) {
    switch (role) {
      case UserRoleType.administrator:
        return 'En tant qu\'administrateur, vous pouvez gérer toutes les propriétés, les agents et les locataires. Vous pouvez également consulter tous les paiements et générer des rapports.';
      case UserRoleType.agent:
        return 'En tant qu\'agent, vous pouvez gérer les propriétés qui vous ont été assignées par l\'administrateur, les locataires associés et enregistrer les paiements.';
      case UserRoleType.tenant:
        return 'En tant que locataire, vous pouvez consulter vos informations de location, effectuer des paiements de loyer et voir l\'historique de vos paiements.';
    }
  }

  /// 获取角色可访问的屏幕列表
  static List<String> getAccessibleScreens(UserRoleType role) {
    switch (role) {
      case UserRoleType.administrator:
        return [
          'dashboard',
          'properties',
          'tenants',
          'payments',
          'reports',
          'profile',
        ];
      case UserRoleType.agent:
        return [
          'dashboard',
          'properties',
          'tenants',
          'payments',
          'profile',
        ];
      case UserRoleType.tenant:
        return [
          'dashboard',
          'payments',
          'profile',
        ];
    }
  }
}