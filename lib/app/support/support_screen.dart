import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final List<Map<String, dynamic>> _faqItems = [
    {
      'question': 'Comment ajouter une nouvelle propriété ?',
      'answer':
          'Pour ajouter une nouvelle propriété, allez dans l\'onglet "Propriétés" et appuyez sur le bouton "+" en haut à droite. Remplissez ensuite le formulaire avec les informations de la propriété.',
    },
    {
      'question': 'Comment enregistrer un paiement ?',
      'answer':
          'Pour enregistrer un paiement, allez dans l\'onglet "Paiements" et appuyez sur le bouton "+" en haut à droite. Sélectionnez le locataire concerné et entrez les détails du paiement.',
    },
    {
      'question': 'Comment attribuer un locataire à une propriété ?',
      'answer':
          'Pour attribuer un locataire à une propriété, allez dans les détails de la propriété et appuyez sur "Attribuer à un locataire". Sélectionnez ensuite le locataire dans la liste.',
    },
    {
      'question': 'Comment générer un reçu ?',
      'answer':
          'Pour générer un reçu, allez dans les détails d\'un paiement et appuyez sur l\'icône d\'impression. Vous pouvez ensuite télécharger ou partager le reçu.',
    },
    {
      'question': 'Comment modifier mes informations personnelles ?',
      'answer':
          'Pour modifier vos informations personnelles, allez dans votre profil en appuyant sur l\'icône de profil en haut à droite, puis appuyez sur "Modifier le profil".',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aide et Support'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildContactSection(),
            const SizedBox(height: 20),
            _buildFAQSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.help_outline,
            size: 60,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          const Text(
            'Centre d\'aide',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Trouvez des réponses à vos questions ou contactez notre support',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nous contacter',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email, color: Colors.blue),
                  title: const Text('Email de support'),
                  subtitle: const Text('support@dekkuwaay.com'),
                  onTap: () {
                    _launchEmail('support@dekkuwaay.com');
                  },
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.phone, color: Colors.green),
                  title: const Text('Téléphone'),
                  subtitle: const Text('+225 21 22 23 24'),
                  onTap: () {
                    _launchPhone('+22521222324');
                  },
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.chat, color: Colors.orange),
                  title: const Text('Chat en direct'),
                  subtitle: const Text('Disponible du lundi au vendredi, 9h-17h'),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Chat en direct à implémenter')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Foire aux questions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: _faqItems.map((item) {
                return _buildFAQItem(item['question'], item['answer']);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(
            answer,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Support Dëkkuwaay',
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir l\'application email')),
        );
      }
    }
  }

  Future<void> _launchPhone(String phoneNumber) async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );

    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir l\'application téléphone')),
        );
      }
    }
  }
}