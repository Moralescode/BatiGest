import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppUtils {
  // Formatage des dates
  static String formatDateTime(DateTime date) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
    return formatter.format(date);
  }

  static String formatDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd/MM/yyyy', 'fr_FR');
    return formatter.format(date);
  }

  // Formatage des nombres
  static String formatCurrency(double amount) {
    final NumberFormat formatter = NumberFormat.decimalPattern('fr_FR');
    return '${formatter.format(amount)} FCFA';
  }

  static String formatNumber(dynamic number) {
    final NumberFormat formatter = NumberFormat.decimalPattern('fr_FR');
    return formatter.format(number);
  }

  // Validation des formulaires
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre email';
    }
    
    // Expression régulière pour valider l'email
    const emailRegex = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    if (!RegExp(emailRegex).hasMatch(value)) {
      return 'Veuillez entrer un email valide';
    }
    
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre mot de passe';
    }
    
    if (value.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères';
    }
    
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer $fieldName';
    }
    
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer le numéro de téléphone';
    }
    
    // Validation pour les numéros ivoiriens
    const phoneRegex = r'^(\+225|0)[1-9][0-9]{7}$';
    if (!RegExp(phoneRegex).hasMatch(value)) {
      return 'Veuillez entrer un numéro ivoirien valide';
    }
    
    return null;
  }

  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer le montant';
    }
    
    if (double.tryParse(value) == null) {
      return 'Veuillez entrer un montant valide';
    }
    
    final amount = double.parse(value);
    if (amount <= 0) {
      return 'Le montant doit être supérieur à zéro';
    }
    
    return null;
  }

  // Utilitaires de conversion
  static Color hexToColor(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  static String colorToHex(Color color) {
    return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';
  }

  // Utilitaires de texte
  static String capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // Utilitaires de date
  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} ans';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} mois';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} j';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} min';
    } else {
      return 'À l\'instant';
    }
  }

  // Utilitaires de réseau
  static bool isNetworkImage(String url) {
    return url.startsWith('http') || url.startsWith('https');
  }
}