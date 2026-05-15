import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String type; // text, code, repoShowcase, question
  final String authorId;
  final String authorName;
  final String authorPhotoUrl;
  final String content;
  final String codeSnippet; // Kept for backward compatibility
  final Map<String, dynamic>? codeSnippetData; // {language: 'dart', code: '...'}
  final Map<String, dynamic>? repoCard; // {name, description, htmlUrl, language, stars, forks}
  final List<String> tags;
  final int likesCount;
  final int commentsCount;
  final int bookmarksCount;
  final int answersCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PostModel({
    required this.id,
    this.type = 'text',
    required this.authorId,
    required this.authorName,
    this.authorPhotoUrl = '',
    required this.content,
    this.codeSnippet = '',
    this.codeSnippetData,
    this.repoCard,
    this.tags = const [],
    this.likesCount = 0,
    this.commentsCount = 0,
    this.bookmarksCount = 0,
    this.answersCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory PostModel.fromMap(Map<String, dynamic> map, String documentId) {
    return PostModel(
      id: documentId,
      type: map['type'] ?? 'text',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      authorPhotoUrl: map['authorPhotoUrl'] ?? '',
      content: map['content'] ?? '',
      codeSnippet: map['codeSnippet'] ?? '',
      codeSnippetData: map['codeSnippetData'] != null ? Map<String, dynamic>.from(map['codeSnippetData']) : null,
      repoCard: map['repoCard'] != null ? Map<String, dynamic>.from(map['repoCard']) : null,
      tags: List<String>.from(map['tags'] ?? []),
      likesCount: map['likesCount'] ?? 0,
      commentsCount: map['commentsCount'] ?? 0,
      bookmarksCount: map['bookmarksCount'] ?? 0,
      answersCount: map['answersCount'] ?? 0,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'authorId': authorId,
      'authorName': authorName,
      'authorPhotoUrl': authorPhotoUrl,
      'content': content,
      'codeSnippet': codeSnippet,
      'codeSnippetData': codeSnippetData,
      'repoCard': repoCard,
      'tags': tags,
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'bookmarksCount': bookmarksCount,
      'answersCount': answersCount,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : FieldValue.serverTimestamp(),
    };
  }

  PostModel copyWith({
    String? id,
    String? type,
    String? authorId,
    String? authorName,
    String? authorPhotoUrl,
    String? content,
    String? codeSnippet,
    Map<String, dynamic>? codeSnippetData,
    Map<String, dynamic>? repoCard,
    List<String>? tags,
    int? likesCount,
    int? commentsCount,
    int? bookmarksCount,
    int? answersCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PostModel(
      id: id ?? this.id,
      type: type ?? this.type,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorPhotoUrl: authorPhotoUrl ?? this.authorPhotoUrl,
      content: content ?? this.content,
      codeSnippet: codeSnippet ?? this.codeSnippet,
      codeSnippetData: codeSnippetData ?? this.codeSnippetData,
      repoCard: repoCard ?? this.repoCard,
      tags: tags ?? this.tags,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      bookmarksCount: bookmarksCount ?? this.bookmarksCount,
      answersCount: answersCount ?? this.answersCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
