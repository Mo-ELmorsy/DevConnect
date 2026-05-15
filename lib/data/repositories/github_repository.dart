import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/github_profile_model.dart';
import '../models/github_repo_model.dart';

class GitHubException implements Exception {
  final String message;
  GitHubException(this.message);

  @override
  String toString() => message;
}

class GitHubRepository {
  static const String _baseUrl = 'https://api.github.com';

  Future<GitHubProfileModel> fetchGitHubProfile(String username) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/users/$username'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return GitHubProfileModel.fromJson(data);
      } else if (response.statusCode == 404) {
        throw GitHubException('GitHub user not found');
      } else if (response.statusCode == 403) {
        throw GitHubException('GitHub API rate limit exceeded');
      } else {
        throw GitHubException('Failed to fetch GitHub profile: ${response.statusCode}');
      }
    } on GitHubException {
      rethrow;
    } catch (e) {
      throw GitHubException('Network error occurred');
    }
  }

  Future<List<GitHubRepoModel>> fetchUserRepositories(String username) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$username/repos?sort=updated&per_page=10'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((repo) => GitHubRepoModel.fromJson(repo)).toList();
      } else if (response.statusCode == 404) {
        throw GitHubException('GitHub user not found');
      } else if (response.statusCode == 403) {
        throw GitHubException('GitHub API rate limit exceeded');
      } else {
        throw GitHubException('Failed to fetch repositories: ${response.statusCode}');
      }
    } on GitHubException {
      rethrow;
    } catch (e) {
      throw GitHubException('Network error occurred');
    }
  }
}
