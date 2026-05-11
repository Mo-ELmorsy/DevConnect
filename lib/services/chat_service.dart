import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';

class ChatService extends GetxService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  Stream<DatabaseEvent> getMessages(String chatId) {
    return _db.ref('chats/$chatId/messages').orderByChild('createdAt').onValue;
  }

  Future<void> sendMessage(String chatId, Map<String, dynamic> message) async {
    await _db.ref('chats/$chatId/messages').push().set({
      ...message,
      'createdAt': ServerValue.timestamp,
    });
    
    // Update last message in conversation
    await _db.ref('conversations/$chatId').update({
      'lastMessage': message['text'] ?? 'Code Snippet',
      'lastMessageAt': ServerValue.timestamp,
    });
  }

  void updateTypingStatus(String chatId, String userId, bool isTyping) {
    _db.ref('chats/$chatId/typing/$userId').set(isTyping);
  }
}
