import 'dart:io';
import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fluttertelegram/app/models/chat_message.dart';

class ChatService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Send text message
  Future<void> sendMessage(String receiverId, String message) async {
    final User? currentUser = _supabase.auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');
    
    final String currentUserId = currentUser.id;
    // Note: Vous devrez peut-être récupérer le nom d'utilisateur d'une autre manière
    // final String senderName = currentUser.userMetadata?['display_name'] ?? 'Anonymous';
    final DateTime timestamp = DateTime.now();

    ChatMessage newMessage = ChatMessage(
      senderId: currentUserId,
      receiverId: receiverId,
      content: message,
      type: MessageType.text,
      timestamp: timestamp,
      isRead: false,
    );

    await _addMessageToChatRoom(currentUserId, receiverId, newMessage);
  }

  // Send image message
  Future<void> sendImage(String receiverId, File imageFile) async {
    final User? currentUser = _supabase.auth.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');
    
    final String currentUserId = currentUser.id;
    // Note: Vous devrez peut-être récupérer le nom d'utilisateur d'une autre manière
    // final String senderName = currentUser.userMetadata?['display_name'] ?? 'Anonymous';
    final DateTime timestamp = DateTime.now();

    // Note: Le stockage de fichiers avec Supabase nécessite une implémentation différente
    // Pour l'instant, je laisse un placeholder
    String downloadUrl = 'placeholder_url';

    // 2. Create a new message with the image URL
    ChatMessage newMessage = ChatMessage(
      senderId: currentUserId,
      receiverId: receiverId,
      content: downloadUrl,
      type: MessageType.image,
      timestamp: timestamp,
      isRead: false,
    );

    await _addMessageToChatRoom(currentUserId, receiverId, newMessage);
  }

  Future<void> _addMessageToChatRoom(
      String userId, String otherUserId, ChatMessage message) async {
    List<String> ids = [userId, otherUserId];
    ids.sort();
    String chatRoomId = ids.join('_');

    // Avec Supabase, nous insérons directement dans la table
    await _supabase
        .from('messages')
        .insert({
          ...message.toJson(),
          'chatRoomId': chatRoomId,
        });
  }

  // Get messages with real-time streaming
  Stream<List<ChatMessage>> getMessages(String userId, String otherUserId) async* {
    List<String> ids = [userId, otherUserId];
    ids.sort();
    String chatRoomId = ids.join('_');

    // Création d'un contrôleur de stream
    final StreamController<List<ChatMessage>> controller = StreamController<List<ChatMessage>>();

    // Configuration du channel en temps réel
    final channel = _supabase.channel('chat_room_$chatRoomId');
    
    // Écoute des changements
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'messages',
      callback: (payload) async {
        // Recharger tous les messages après chaque changement
        final messages = await _fetchMessages(chatRoomId);
        controller.add(messages);
      },
    ).subscribe();
    
    // Charger les messages initiaux
    final initialMessages = await _fetchMessages(chatRoomId);
    controller.add(initialMessages);
    
    // Retourner le stream
    yield* controller.stream.asBroadcastStream();
  }

  Future<List<ChatMessage>> _fetchMessages(String chatRoomId) async {
    final response = await _supabase
        .from('messages')
        .select()
        .eq('chatRoomId', chatRoomId)
        .order('timestamp', ascending: true);

    return response.map((data) => ChatMessage.fromJson(data)).toList();
  }

  // Mark message as read
  Future<void> markMessageAsRead(
      String userId, String otherUserId, String messageId) async {
    List<String> ids = [userId, otherUserId];
    ids.sort();
    // String chatRoomId = ids.join('_'); // Unused variable

    await _supabase
        .from('messages')
        .update({'isRead': true})
        .eq('id', messageId);
  }
}