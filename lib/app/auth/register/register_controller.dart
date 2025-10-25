import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/app_user.dart';

class RegisterController {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String?> createUserWithEmailAndPassword(
      String email, String password, String displayName) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'display_name': displayName,
        },
      );
      
      if (response.user != null) {
        AppUser newUser = AppUser(
          uid: response.user!.id,
          email: email,
          displayName: displayName,
          lastSeen: DateTime.now(),
        );

        await _supabase
            .from('users')
            .insert(newUser.toJson());
      }

      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
}