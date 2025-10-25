import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:fluttertelegram/app/models/user_role.dart';
import 'package:fluttertelegram/app/services/user_role_service.dart';
import 'package:fluttertelegram/core/routes/app_routes.dart';
import 'package:fluttertelegram/app/models/app_user.dart';
import 'package:fluttertelegram/app/profile/edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserRoleService _userRoleService = UserRoleService();
  final SupabaseClient _supabase = Supabase.instance.client;
  
  UserRoleType? _userRole;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final userRole = await _userRoleService.getUserRole(user.id);
      
      setState(() {
        _userRole = userRole?.roleType ?? UserRoleType.tenant;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors du chargement du profil: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _supabase.auth.currentUser;
    
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: const Center(child: Text('Utilisateur non connecté')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildProfileHeader(user),
                  const SizedBox(height: 24),
                  _buildProfileDetails(user),
                  const SizedBox(height: 24),
                  _buildRoleSection(),
                  const SizedBox(height: 24),
                  _buildActionButtons(user),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader(User user) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 50,
          child: Icon(Icons.person, size: 50),
        ),
        const SizedBox(height: 16),
        Text(
          user.userMetadata?['display_name'] ?? 'Utilisateur',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          user.email ?? '',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileDetails(User user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informations du compte',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('ID Utilisateur', user.id),
            const SizedBox(height: 8),
            _buildInfoRow('Email', user.email ?? 'Non défini'),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Dernière connexion', 
              user.lastSignInAt != null 
                ? '${DateTime.parse(user.lastSignInAt!).day}/${DateTime.parse(user.lastSignInAt!).month}/${DateTime.parse(user.lastSignInAt!).year}' 
                : 'Non défini'
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rôle dans l\'application',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Rôle actuel', _getUserRoleText(_userRole)),
            const SizedBox(height: 16),
            const Text(
              'Description du rôle:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _getUserRoleDescription(_userRole),
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(User user) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _editProfile(user),
            child: const Text('Modifier le profil'),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _signOut,
            child: const Text('Déconnexion'),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
          width: 150,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      ],
    );
  }

  String _getUserRoleText(UserRoleType? role) {
    switch (role) {
      case UserRoleType.administrator:
        return 'Administrateur';
      case UserRoleType.agent:
        return 'Agent';
      case UserRoleType.tenant:
        return 'Locataire';
      default:
        return 'Utilisateur';
    }
  }

  String _getUserRoleDescription(UserRoleType? role) {
    switch (role) {
      case UserRoleType.administrator:
        return 'En tant qu\'administrateur, vous pouvez gérer toutes les propriétés, les agents et les locataires. Vous pouvez également consulter tous les paiements et générer des rapports.';
      case UserRoleType.agent:
        return 'En tant qu\'agent, vous pouvez gérer les propriétés qui vous ont été assignées par l\'administrateur, les locataires associés et enregistrer les paiements.';
      case UserRoleType.tenant:
        return 'En tant que locataire, vous pouvez consulter vos informations de location, effectuer des paiements de loyer et voir l\'historique de vos paiements.';
      default:
        return 'Rôle utilisateur standard.';
    }
  }

  Future<void> _editProfile(User user) async {
    final appUser = AppUser(
      uid: user.id,
      email: user.email ?? '',
      displayName: user.userMetadata?['display_name'] ?? '',
      lastSeen: DateTime.now(),
    );
    
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(user: appUser),
      ),
    );
    
    if (result == true) {
      // Rafraîchir les données du profil
      setState(() {
        _isLoading = true;
      });
      _loadUserProfile();
    }
  }

  Future<void> _signOut() async {
    try {
      await _supabase.auth.signOut();
      if (!context.mounted) return;
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la déconnexion: $e')),
        );
      }
    }
  }
}