import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/auth/login/login_screen.dart';
import 'package:fluttertelegram/app/auth/register/register_screen.dart';
import 'package:fluttertelegram/app/chat/chat_screen.dart';
import 'package:fluttertelegram/app/home/home_screen.dart';
import 'package:fluttertelegram/app/models/app_user.dart';
import 'package:fluttertelegram/app/profile/profile_screen.dart';
import 'package:fluttertelegram/core/routes/app_routes.dart';

class AppPages {
  static Map<String, WidgetBuilder> get routes {
    return {
      AppRoutes.login: (context) => const LoginScreen(),
      AppRoutes.register: (context) => const RegisterScreen(),
      AppRoutes.home: (context) => const HomeScreen(),
      AppRoutes.profile: (context) => const ProfileScreen(),
      AppRoutes.chat: (context) => ChatScreen(
        user: ModalRoute.of(context)!.settings.arguments as AppUser,
      ),
    };
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == AppRoutes.chat) {
      final user = settings.arguments as AppUser;
      return MaterialPageRoute(
        builder: (context) {
          return ChatScreen(user: user);
        },
      );
    }
    return null;
  }
}