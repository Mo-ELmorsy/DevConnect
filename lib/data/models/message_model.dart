class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String receiverId;
  final String text;
  final Map<String, dynamic>? codeSnippet; // {language: 'dart', code: '...'}
  final String messageType; // text, code
  final bool isSeen;
  final DateTime? createdAt;

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.receiverId,
    this.text = '',
    this.codeSnippet,
    this.messageType = 'text',
    this.isSeen = false,
    this.createdAt,
  });

  factory MessageModel.fromMap(Map<dynamic, dynamic> map, String key) {
    return MessageModel(
      id: key,
      conversationId: map['conversationId'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      text: map['text'] ?? '',
      codeSnippet: map['codeSnippet'] != null ? Map<String, dynamic>.from(map['codeSnippet']) : null,
      messageType: map['messageType'] ?? 'text',
      isSeen: map['isSeen'] ?? false,
      createdAt: map['createdAt'] != null ? DateTime.fromMillisecondsSinceEpoch(map['createdAt']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'conversationId': conversationId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'codeSnippet': codeSnippet,
      'messageType': messageType,
      'isSeen': isSeen,
      'createdAt': createdAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
    };
  }
}
