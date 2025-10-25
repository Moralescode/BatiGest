import 'package:flutter/material.dart';
import 'package:fluttertelegram/core/routes/app_routes.dart';
import 'package:fluttertelegram/app/home/home_screen.dart';
import 'package:fluttertelegram/app/auth/login/login_screen.dart';
import 'package:fluttertelegram/app/auth/register/register_screen.dart';
import 'package:fluttertelegram/app/profile/profile_screen.dart';
import 'package:fluttertelegram/app/profile/edit_profile_screen.dart';
import 'package:fluttertelegram/app/properties/properties_screen.dart';
import 'package:fluttertelegram/app/properties/add_property_screen.dart';
import 'package:fluttertelegram/app/properties/edit_property_screen.dart';
import 'package:fluttertelegram/app/properties/property_detail_screen.dart';
import 'package:fluttertelegram/app/tenants/tenants_screen.dart';
import 'package:fluttertelegram/app/tenants/add_tenant_screen.dart';
import 'package:fluttertelegram/app/tenants/edit_tenant_screen.dart';
import 'package:fluttertelegram/app/tenants/tenant_detail_screen.dart';
import 'package:fluttertelegram/app/payments/payments_screen.dart';
import 'package:fluttertelegram/app/payments/record_payment_screen.dart';
import 'package:fluttertelegram/app/payments/edit_payment_screen.dart';
import 'package:fluttertelegram/app/payments/payment_detail_screen.dart';
import 'package:fluttertelegram/app/notifications/notifications_screen.dart';
import 'package:fluttertelegram/app/settings/settings_screen.dart';
import 'package:fluttertelegram/app/support/support_screen.dart';
import 'package:fluttertelegram/app/reports/reports_screen.dart';
import 'package:fluttertelegram/app/reports/reports_detail_screen.dart' as reports_detail;
import 'package:fluttertelegram/app/properties/advanced_search_screen.dart';
import 'package:fluttertelegram/app/documents/documents_screen.dart';
import 'package:fluttertelegram/app/reminders/reminders_screen.dart';
import 'package:fluttertelegram/app/dashboard/dashboard_screen.dart';
import 'package:fluttertelegram/app/contracts/contracts_screen.dart';
import 'package:fluttertelegram/app/contracts/add_contract_screen.dart';
import 'package:fluttertelegram/app/contracts/contract_detail_screen.dart';
import 'package:fluttertelegram/app/contracts/expiring_contracts_screen.dart';
import 'package:fluttertelegram/app/models/app_user.dart';
import 'package:fluttertelegram/app/models/property.dart';
import 'package:fluttertelegram/app/models/tenant.dart';
import 'package:fluttertelegram/app/models/payment.dart';
import 'package:fluttertelegram/app/models/contract.dart';
// Import visit screens
import 'package:fluttertelegram/app/visits/visits_screen.dart';
import 'package:fluttertelegram/app/visits/schedule_visit_screen.dart';
import 'package:fluttertelegram/app/visits/visit_detail_screen.dart';
import 'package:fluttertelegram/app/models/visit.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      
      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      
      case AppRoutes.editProfile:
        final args = settings.arguments;
        if (args is AppUser) {
          return MaterialPageRoute(
            builder: (_) => EditProfileScreen(user: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const ProfileScreen()); // Fallback to profile screen
      
      case AppRoutes.properties:
        return MaterialPageRoute(builder: (_) => const PropertiesScreen());
      
      case AppRoutes.addProperty:
        return MaterialPageRoute(builder: (_) => const AddPropertyScreen());
      
      case AppRoutes.editProperty:
        final args = settings.arguments;
        if (args is Property) {
          return MaterialPageRoute(
            builder: (_) => EditPropertyScreen(property: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const PropertiesScreen()); // Fallback to properties screen
      
      case AppRoutes.propertyDetail:
        final args = settings.arguments;
        if (args is Property) {
          return MaterialPageRoute(
            builder: (_) => PropertyDetailScreen(property: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const PropertiesScreen()); // Fallback to properties screen
      
      case AppRoutes.tenants:
        return MaterialPageRoute(builder: (_) => const TenantsScreen());
      
      case AppRoutes.addTenant:
        return MaterialPageRoute(builder: (_) => const AddTenantScreen());
      
      case AppRoutes.editTenant:
        final args = settings.arguments;
        if (args is Tenant) {
          return MaterialPageRoute(
            builder: (_) => EditTenantScreen(tenant: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const TenantsScreen()); // Fallback to tenants screen
      
      case AppRoutes.tenantDetail:
        final args = settings.arguments;
        if (args is Tenant) {
          return MaterialPageRoute(
            builder: (_) => TenantDetailScreen(tenant: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const TenantsScreen()); // Fallback to tenants screen
      
      case AppRoutes.payments:
        return MaterialPageRoute(builder: (_) => const PaymentsScreen());
      
      case AppRoutes.recordPayment:
        return MaterialPageRoute(builder: (_) => const RecordPaymentScreen());
      
      case AppRoutes.editPayment:
        final args = settings.arguments;
        if (args is Payment) {
          return MaterialPageRoute(
            builder: (_) => EditPaymentScreen(payment: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const PaymentsScreen()); // Fallback to payments screen
      
      case AppRoutes.paymentDetail:
        final args = settings.arguments;
        if (args is Payment) {
          return MaterialPageRoute(
            builder: (_) => PaymentDetailScreen(payment: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const PaymentsScreen()); // Fallback to payments screen
      
      case AppRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      
      case AppRoutes.support:
        return MaterialPageRoute(builder: (_) => const SupportScreen());
      
      // case AppRoutes.chat:
      //   return MaterialPageRoute(builder: (_) => const ChatScreen());
      
      case AppRoutes.reports:
        return MaterialPageRoute(builder: (_) => const ReportsScreen());
      
      case AppRoutes.reportsDetail:
        return MaterialPageRoute(builder: (_) => const reports_detail.ReportsDetailScreen());
      
      case AppRoutes.advancedSearch:
        return MaterialPageRoute(builder: (_) => const AdvancedSearchScreen());
      
      case AppRoutes.documents:
        final args = settings.arguments;
        if (args is Property) {
          return MaterialPageRoute(
            builder: (_) => DocumentsScreen(property: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const PropertiesScreen()); // Fallback to properties screen
      
      case AppRoutes.reminders:
        return MaterialPageRoute(builder: (_) => const RemindersScreen());
      
      case AppRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      
      case AppRoutes.contracts:
        return MaterialPageRoute(builder: (_) => const ContractsScreen());
      
      case AppRoutes.addContract:
        return MaterialPageRoute(builder: (_) => const AddContractScreen());
      
      case AppRoutes.contractDetail:
        final args = settings.arguments;
        if (args is Tenant) {
          return MaterialPageRoute(
            builder: (_) => ContractDetailScreen(tenant: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const ContractsScreen()); // Fallback to contracts screen
      
      case AppRoutes.expiringContracts:
        return MaterialPageRoute(builder: (_) => const ExpiringContractsScreen());
      
      case AppRoutes.visits:
        return MaterialPageRoute(builder: (_) => const VisitsScreen());
      
      case AppRoutes.scheduleVisit:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ScheduleVisitScreen(
            properties: args['properties'] as List<Property>,
            tenants: args['tenants'] as List<Tenant>,
          ),
        );
      
      case AppRoutes.visitDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => VisitDetailScreen(
            visit: args['visit'] as Visit,
            property: args['property'] as Property?,
            tenant: args['tenant'] as Tenant?,
          ),
        );
      
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route inconnue: ${settings.name}'),
            ),
          ),
        );
    }
  }
}