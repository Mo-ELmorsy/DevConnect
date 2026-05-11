import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String githubUsername;
  final String name;
  final String bio;
  final String avatarUrl;
  final List<String> skills;
  final int followersCount;
  final int followingCount;
  final bool isOpenToWork;
  final String? githubToken;

  UserModel({
    required this.uid,
    required this.githubUsername,
    required this.name,
    required this.bio,
    required this.avatarUrl,
    required this.skills,
    required this.followersCount,
    required this.followingCount,
    this.isOpenToWork = false,
    this.githubToken,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      githubUsername: data['githubUsername'] ?? '',
      name: data['name'] ?? '',
      bio: data['bio'] ?? '',
      avatarUrl: data['avatarUrl'] ?? '',
      skills: List<String>.from(data['skills'] ?? []),
      followersCount: data['followersCount'] ?? 0,
      followingCount: data['followingCount'] ?? 0,
      isOpenToWork: data['isOpenToWork'] ?? false,
      githubToken: data['githubToken'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'githubUsername': githubUsername,
      'name': name,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'skills': skills,
      'followersCount': followersCount,
      'followingCount': followingCount,
      'isOpenToWork': isOpenToWork,
      'githubToken': githubToken,
    };
  }
}
