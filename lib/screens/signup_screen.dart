import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignUpScreen extends StatefulWidget {
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late bool _isLoading;
  late DateTime _lastRequestTime;
  static const int coolDownWindow = 2000; // 2 secondes

  @override
  void initState() {
    super.initState();
    _isLoading = false;
    _lastRequestTime = DateTime.now().subtract(const Duration(seconds: 1));
  }

  Future<void> _onSignUpPressed() async {
    if (_formKey.currentState!.validate()) {
      String name = _nameController.text;
      String email = _emailController.text;
      String password = _passwordController.text;

      // Vérification de la confirmation du mot de passe
      if (password != _confirmPasswordController.text) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Les mots de passe ne correspondent pas")),
          );
        }
        return;
      }

      // Calcul du temps écoulé depuis la dernière requête
      Duration timeSinceLastRequest = DateTime.now().difference(_lastRequestTime);

      if (timeSinceLastRequest.inMilliseconds < coolDownWindow) {
        int remainingMs = coolDownWindow - timeSinceLastRequest.inMilliseconds;
        int seconds = remainingMs ~/ 1000;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Veuillez attendre $seconds secondes avant de réessayer")),
          );
        }
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        // ✅ Utilisation correcte de Supabase Auth
        final response = await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
          data: {
            'name': name,
          },
        );

        if (response.user == null) {
          // Afficher un message d'erreur en français
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Échec de l'inscription")),
            );
          }
        } else {
          // Redirection vers la page d'accueil ou autre
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/home');
          }
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Une erreur inattendue s'est produite")),
          );
        }
      } finally {
        setState(() {
          _isLoading = false;
          _lastRequestTime = DateTime.now();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Inscription")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: "Nom complet"),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Veuillez entrer votre nom";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: "Email"),
                validator: (value) {
                  if (value == null || !value.contains('@')) {
                    return "Veuillez entrer un email valide";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(labelText: "Mot de passe"),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return "Le mot de passe doit faire au moins 6 caractères";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmPasswordController,
                decoration: InputDecoration(labelText: "Confirmer le mot de passe"),
                obscureText: true,
                validator: (value) {
                  if (value == null || value != _passwordController.text) {
                    return "Les mots de passe ne correspondent pas";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _onSignUpPressed,
                child: _isLoading
                    ? CircularProgressIndicator()
                    : Text("S'inscrire"),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/login');
                },
                child: Text("Vous avez déjà un compte? Se connecter"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}