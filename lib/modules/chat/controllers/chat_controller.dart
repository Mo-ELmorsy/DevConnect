import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/conversation_model.dart';
import '../../../data/models/message_model.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../data/repositories/user_repository.dart';
import '../../auth/controllers/auth_controller.dart';
import 'dart:async';

class ChatController extends GetxController {
  final ChatRepository _chatRepo = Get.find<ChatRepository>();
  final UserRepository _userRepo = Get.find<UserRepository>();
  final AuthController _authController = Get.find<AuthController>();

  // Streams
  StreamSubscription? _conversationsSub;
  StreamSubscription? _messagesSub;

  // State
  final RxList<ConversationModel> conversations = <ConversationModel>[].obs;
  final RxBool isLoadingConversations = true.obs;

  final Rx<ConversationModel?> activeConversation = Rx<ConversationModel?>(null);
  final RxList<MessageModel> messages = <MessageModel>[].obs;
  final RxBool isLoadingMessages = false.obs;

  // Input Controllers
  final messageTextController = TextEditingController();

  // Used for target user fetching
  String get currentUserId => _authController.currentUser.value?.uid ?? '';

  @override
  void onInit() {
    super.onInit();
    _loadConversations();
  }

  @override
  void onClose() {
    _conversationsSub?.cancel();
    _messagesSub?.cancel();
    messageTextController.dispose();
    super.onClose();
  }

  void _loadConversations() {
    if (currentUserId.isEmpty) {
      isLoadingConversations.value = false;
      return;
    }

    isLoadingConversations.value = true;
    _conversationsSub = _chatRepo.getConversationsStream(currentUserId).listen((convs) {
      conversations.assignAll(convs);
      isLoadingConversations.value = false;
    }, onError: (e) {
      isLoadingConversations.value = false;
      Get.snackbar('Error', 'Failed to load conversations: $e');
    });
  }

  Future<void> openChatWithUser(String targetUserId) async {
    if (currentUserId.isEmpty || targetUserId.isEmpty || currentUserId == targetUserId) return;

    try {
      Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);
      
      final targetUser = await _userRepo.getUserProfile(targetUserId);
      if (targetUser == null) {
        Get.back();
        Get.snackbar('Error', 'User not found');
        return;
      }
      
      final currentUserModel = await _userRepo.getUserProfile(currentUserId);
      if (currentUserModel == null) {
        Get.back();
        return;
      }

      final convId = await _chatRepo.createOrGetConversation(currentUserModel, targetUser);
      
      Get.back(); // close loading dialog
      openConversation(convId);
      
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      Get.snackbar('Error', 'Could not start conversation: $e');
    }
  }

  void openConversation(String conversationId) {
    // Find conversation locally to set active, or wait for stream
    final conv = conversations.firstWhereOrNull((c) => c.id == conversationId);
    activeConversation.value = conv;
    
    // Start listening to messages
    isLoadingMessages.value = true;
    _messagesSub?.cancel();
    messages.clear();
    
    _messagesSub = _chatRepo.getMessagesStream(conversationId).listen((msgs) {
      messages.assignAll(msgs);
      isLoadingMessages.value = false;
      
      // Mark as seen
      _chatRepo.markMessagesAsSeen(conversationId, currentUserId);
    }, onError: (e) {
      isLoadingMessages.value = false;
    });
    
    Get.toNamed('/chat', arguments: conversationId);
  }

  Future<void> sendTextMessage() async {
    final text = messageTextController.text.trim();
    if (text.isEmpty || activeConversation.value == null || currentUserId.isEmpty) return;
    
    final conv = activeConversation.value!;
    final receiverId = conv.participantIds.firstWhere((id) => id != currentUserId, orElse: () => '');
    
    if (receiverId.isEmpty) return;
    
    messageTextController.clear();
    
    try {
      await _chatRepo.sendMessage(
        conversationId: conv.id,
        senderId: currentUserId,
        receiverId: receiverId,
        text: text,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message');
      messageTextController.text = text; // restore
    }
  }

  String getOtherParticipantName(ConversationModel conv) {
    final otherId = conv.participantIds.firstWhere((id) => id != currentUserId, orElse: () => '');
    return conv.participantNames[otherId] ?? 'Unknown User';
  }
}
