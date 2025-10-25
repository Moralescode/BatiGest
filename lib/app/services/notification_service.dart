import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/notification.dart';

class NotificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Récupère les notifications d'un utilisateur
  Future<List<AppNotification>> getNotifications(String userId) async {
    try {
      final response = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return response.map((data) => AppNotification.fromJson(data)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des notifications: $e');
    }
  }

  /// Récupère les notifications non lues d'un utilisateur
  Stream<List<AppNotification>> getUnreadNotifications(String userId) {
    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((list) => list.map((data) => AppNotification.fromJson(data)).toList());
  }

  /// Récupère toutes les notifications d'un utilisateur
  Stream<List<AppNotification>> getAllNotifications(String userId) {
    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((list) => list.map((data) => AppNotification.fromJson(data)).toList());
  }

  /// Marque une notification comme lue
  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      throw Exception('Erreur lors du marquage comme lu: $e');
    }
  }

  /// Supprime une notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .delete()
          .eq('id', notificationId);
    } catch (e) {
      throw Exception('Erreur lors de la suppression de la notification: $e');
    }
  }

  /// Crée une nouvelle notification
  Future<AppNotification> createNotification({
    required String userId,
    required String title,
    required String message,
  }) async {
    try {
      final response = await _supabase.from('notifications').insert({
        'user_id': userId,
        'title': title,
        'message': message,
        'is_read': false,
      }).select();

      return AppNotification.fromJson(response.first);
    } catch (e) {
      throw Exception('Erreur lors de la création de la notification: $e');
    }
  }
}