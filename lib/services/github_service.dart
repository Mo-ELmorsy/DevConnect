import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../models/user_model.dart';

class GitHubService extends GetxService {
  final String _baseUrl = 'https://api.github.com';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> syncGitHubProfile(String uid, String token) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/user'),
        headers: {'Authorization': 'token $token'},
      );

      if (response.statusCode == 200) {
        final userData = json.decode(response.body);
        
        UserModel user = UserModel(
          uid: uid,
          githubUsername: userData['login'],
          name: userData['name'] ?? userData['login'],
          bio: userData['bio'] ?? '',
          avatarUrl: userData['avatar_url'],
          skills: [], // To be edited by user
          followersCount: userData['followers'],
          followingCount: userData['following'],
          githubToken: token, // Should be encrypted in production
        );

        await _firestore.collection('users').doc(uid).set(user.toFirestore());
      } else {
        throw ApiException('Failed to fetch GitHub profile', statusCode: response.statusCode);
      }
    } catch (e) {
      print('GitHub Sync Error: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getRepositories(String username) async {
    final response = await http.get(Uri.parse('$_baseUrl/users/$username/repos?sort=updated&per_page=6'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getContributionEvents(String username) async {
    final response = await http.get(Uri.parse('$_baseUrl/users/$username/events'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    return [];
  }
  
  Future<Map<String, dynamic>> getLanguageStats(String username) async {
    // This is a simplified version. A real implementation would aggregate languages from all repos.
    final repos = await getRepositories(username);
    Map<String, int> languages = {};
    for (var repo in repos) {
      String? lang = repo['language'];
      if (lang != null) {
        languages[lang] = (languages[lang] ?? 0) + 1;
      }
    }
    return languages;
  }
}
