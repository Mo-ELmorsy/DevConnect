import 'package:cloud_firestore/cloud_firestore.dart';

enum PostType { text, codeChallenge, repository, question }

class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String authorAvatar;
  final PostType type;
  final String content;
  final Map<String, String>? codeSnippet; // {language: 'dart', code: '...'}
  final Map<String, dynamic>? repoCard;
  final List<String> tags;
  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorAvatar,
    required this.type,
    required this.content,
    this.codeSnippet,
    this.repoCard,
    required this.tags,
    this.likesCount = 0,
    this.commentsCount = 0,
    required this.createdAt,
  });

  factory PostModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      authorName: data['authorName'] ?? '',
      authorAvatar: data['authorAvatar'] ?? '',
      type: PostType.values.firstWhere((e) => e.toString().split('.').last == data['type']),
      content: data['content'] ?? '',
      codeSnippet: data['codeSnippet'] != null ? Map<String, String>.from(data['codeSnippet']) : null,
      repoCard: data['repoCard'],
      tags: List<String>.from(data['tags'] ?? []),
      likesCount: data['likesCount'] ?? 0,
      commentsCount: data['commentsCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'authorId': authorId,
      'authorName': authorName,
      'authorAvatar': authorAvatar,
      'type': type.toString().split('.').last,
      'content': content,
      'codeSnippet': codeSnippet,
      'repoCard': repoCard,
      'tags': tags,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
