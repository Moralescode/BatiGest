
class MobilePaymentService {
  // Liste des opérateurs mobiles disponibles au Côte d'Ivoire
  static final List<Map<String, String>> mobileOperators = [
    {
      'id': 'orange_money',
      'name': 'Orange Money',
      'color': 'FF6600', // Orange
      'code': '*144#',
    },
    {
      'id': 'mtn_money',
      'name': 'MTN Money',
      'color': 'FF0000', // Rouge
      'code': '*145#',
    },
    {
      'id': 'wave',
      'name': 'Wave',
      'color': '0066CC', // Bleu
      'code': '*111#',
    },
    {
      'id': 'moov_money',
      'name': 'Moov Money',
      'color': '009900', // Vert
      'code': '*111#',
    },
  ];

  /// Récupère les informations d'un opérateur par son ID
  static Map<String, String>? getOperatorById(String id) {
    try {
      return mobileOperators.firstWhere((operator) => operator['id'] == id);
    } catch (e) {
      return null;
    }
  }

  /// Simule un paiement mobile
  static Future<Map<String, dynamic>> processMobilePayment({
    required String operatorId,
    required String phoneNumber,
    required double amount,
  }) async {
    // Vérifier que l'opérateur est valide
    final operator = getOperatorById(operatorId);
    if (operator == null) {
      throw Exception('Opérateur mobile non valide');
    }

    // Vérifier que le numéro de téléphone est valide
    if (!isValidPhoneNumber(phoneNumber)) {
      throw Exception('Numéro de téléphone non valide');
    }

    // Simuler un délai de traitement
    await Future.delayed(const Duration(seconds: 2));

    // Simuler un succès ou un échec aléatoire (90% de succès)
    final isSuccess = DateTime.now().millisecondsSinceEpoch % 10 != 0;
    
    if (isSuccess) {
      // Générer un ID de transaction fictif
      final transactionId = 'TXN${DateTime.now().millisecondsSinceEpoch}';
      
      return {
        'success': true,
        'transactionId': transactionId,
        'message': 'Paiement effectué avec succès via ${operator['name']}',
      };
    } else {
      return {
        'success': false,
        'transactionId': null,
        'message': 'Échec du paiement. Veuillez réessayer.',
      };
    }
  }

  /// Valide un numéro de téléphone
  static bool isValidPhoneNumber(String phoneNumber) {
    // Retirer tous les caractères non numériques
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    
    // Vérifier si c'est un numéro ivoirien
    if (cleanedNumber.startsWith('225') && cleanedNumber.length == 11) {
      return true; // Format international (+225)
    } else if (cleanedNumber.startsWith('0') && cleanedNumber.length == 10) {
      return true; // Format local (0)
    }
    
    return false;
  }

  /// Formate un numéro de téléphone
  static String formatPhoneNumber(String phoneNumber) {
    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    
    if (cleanedNumber.startsWith('225') && cleanedNumber.length == 11) {
      // Format international: +225 XX XX XX XX
      return '+${cleanedNumber.substring(0, 3)} ${cleanedNumber.substring(3, 5)} ${cleanedNumber.substring(5, 7)} ${cleanedNumber.substring(7, 9)} ${cleanedNumber.substring(9, 11)}';
    } else if (cleanedNumber.startsWith('0') && cleanedNumber.length == 10) {
      // Format local: 0X XX XX XX XX
      return '${cleanedNumber.substring(0, 1)} ${cleanedNumber.substring(1, 3)} ${cleanedNumber.substring(3, 5)} ${cleanedNumber.substring(5, 7)} ${cleanedNumber.substring(7, 9)} ${cleanedNumber.substring(9, 10)}';
    }
    
    return phoneNumber; // Retourner tel quel si le format n'est pas reconnu
  }
}