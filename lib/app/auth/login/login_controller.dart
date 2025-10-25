import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  final SupabaseClient supabase = Supabase.instance.client;

  Future<void> seConnecter(String email, String motDePasse) async {
    try {
      final AuthResponse reponse = await supabase.auth.signInWithPassword(
        email: email,
        password: motDePasse,
      );
      
      if (reponse.user != null) {
        // Connexion réussie
        Get.offAllNamed('/accueil');
      } else {
        // Échec de la connexion
        Get.snackbar('Erreur', 'La connexion a échoué. Veuillez réessayer.');
      }
    } on AuthException catch (erreur) {
      // Gestion des erreurs d'authentification Supabase
      Get.snackbar('Erreur', erreur.message);
    } catch (erreur) {
      // Gestion des autres erreurs
      Get.snackbar('Erreur', 'Une erreur inattendue s\'est produite');
    }
  }

  Future<void> seDeconnecter() async {
    await supabase.auth.signOut();
    Get.offAllNamed('/connexion');
  }

  // Vous pouvez ajouter d'autres méthodes selon vos besoins, comme :
  // - Réinitialisation du mot de passe
  // - Vérification si l'utilisateur est connecté
  // - Récupération de l'utilisateur actuel, etc.
}