import 'package:firebase_database/firebase_database.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import '../models/user_model.dart';

class ChatRepository {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  
  // Creates or gets an existing conversation between current user and target user
  Future<String> createOrGetConversation(UserModel currentUser, UserModel targetUser) async {
    final uid1 = currentUser.uid;
    final uid2 = targetUser.uid;
    
    // Create a consistent ID based on UIDs
    final conversationId = uid1.compareTo(uid2) < 0 ? '${uid1}_$uid2' : '${uid2}_$uid1';
    
    final convRef = _db.ref().child('conversations').child(conversationId);
    final snapshot = await convRef.get();
    
    if (!snapshot.exists) {
      // Create new conversation
      final newConv = ConversationModel(
        id: conversationId,
        participantIds: [uid1, uid2],
        participantNames: {
          uid1: currentUser.displayName.isNotEmpty ? currentUser.displayName : 'User',
          uid2: targetUser.displayName.isNotEmpty ? targetUser.displayName : 'User'
        },
        participantAvatars: {
          uid1: '', // Can pull from profile if needed later
          uid2: ''
        },
        unreadCounts: {
          uid1: 0,
          uid2: 0,
        },
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await convRef.set(newConv.toMap());
      
      // Update userConversations index
      await _db.ref().child('userConversations').child(uid1).child(conversationId).set(true);
      await _db.ref().child('userConversations').child(uid2).child(conversationId).set(true);
    }
    
    return conversationId;
  }
  
  // Send a message
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String receiverId,
    String text = '',
    Map<String, dynamic>? codeSnippet,
    String messageType = 'text',
  }) async {
    final messagesRef = _db.ref().child('conversationMessages').child(conversationId).push();
    
    final message = MessageModel(
      id: messagesRef.key ?? '',
      conversationId: conversationId,
      senderId: senderId,
      receiverId: receiverId,
      text: text,
      codeSnippet: codeSnippet,
      messageType: messageType,
      createdAt: DateTime.now(),
    );
    
    await messagesRef.set(message.toMap());
    
    // Update conversation last message and unread count
    final convRef = _db.ref().child('conversations').child(conversationId);
    
    // Use transaction to safely increment unread count
    await convRef.runTransaction((Object? post) {
      if (post == null) {
        return Transaction.abort();
      }
      
      Map<String, dynamic> p = Map<String, dynamic>.from(post as Map);
      
      p['lastMessage'] = messageType == 'code' ? 'Sent a code snippet' : text;
      p['lastMessageAt'] = message.createdAt?.millisecondsSinceEpoch;
      p['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
      
      Map<String, dynamic> unreadCounts = Map<String, dynamic>.from(p['unreadCounts'] ?? {});
      unreadCounts[receiverId] = (unreadCounts[receiverId] ?? 0) + 1;
      p['unreadCounts'] = unreadCounts;
      
      return Transaction.success(p);
    });
  }
  
  Stream<List<ConversationModel>> getConversationsStream(String currentUserId) {
    // We listen to userConversations index, then map to actual conversations
    return _db.ref().child('userConversations').child(currentUserId).onValue.asyncMap((event) async {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> userConvs = event.snapshot.value as Map<dynamic, dynamic>;
      final List<ConversationModel> conversations = [];
      
      for (final convId in userConvs.keys) {
        final convSnapshot = await _db.ref().child('conversations').child(convId).get();
        if (convSnapshot.exists && convSnapshot.value != null) {
          conversations.add(ConversationModel.fromMap(convSnapshot.value as Map<dynamic, dynamic>, convId));
        }
      }
      
      conversations.sort((a, b) {
        final aTime = a.lastMessageAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.lastMessageAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
      
      return conversations;
    });
  }
  
  Stream<List<MessageModel>> getMessagesStream(String conversationId) {
    return _db.ref().child('conversationMessages').child(conversationId).orderByChild('createdAt').onValue.map((event) {
      if (event.snapshot.value == null) return [];
      
      final Map<dynamic, dynamic> messagesMap = event.snapshot.value as Map<dynamic, dynamic>;
      final List<MessageModel> messages = [];
      
      messagesMap.forEach((key, value) {
        messages.add(MessageModel.fromMap(value as Map<dynamic, dynamic>, key));
      });
      
      messages.sort((a, b) {
        final aTime = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return aTime.compareTo(bTime);
      });
      
      return messages;
    });
  }
  
  Future<void> markMessagesAsSeen(String conversationId, String currentUserId) async {
    final convRef = _db.ref().child('conversations').child(conversationId);
    
    await convRef.runTransaction((Object? post) {
      if (post == null) {
        return Transaction.abort();
      }
      
      Map<String, dynamic> p = Map<String, dynamic>.from(post as Map);
      Map<String, dynamic> unreadCounts = Map<String, dynamic>.from(p['unreadCounts'] ?? {});
      unreadCounts[currentUserId] = 0;
      p['unreadCounts'] = unreadCounts;
      
      return Transaction.success(p);
    });
  }
}
