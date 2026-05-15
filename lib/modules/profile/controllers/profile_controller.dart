import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../data/models/github_profile_model.dart';
import '../../../data/models/github_repo_model.dart';
import '../../../data/repositories/github_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class ProfileController extends GetxController {
  final UserRepository _userRepo = Get.find<UserRepository>();
  final GitHubRepository _githubRepo = Get.find<GitHubRepository>();
  final AuthController _authController = Get.find<AuthController>();

  final Rx<UserModel?> userProfile = Rx<UserModel?>(null);
  final RxBool isLoading = true.obs;

  final githubUsernameController = TextEditingController();
  final Rx<GitHubProfileModel?> githubProfile = Rx<GitHubProfileModel?>(null);
  final RxList<GitHubRepoModel> githubRepos = <GitHubRepoModel>[].obs;
  final RxBool isGithubLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadProfile();
  }

  @override
  void onClose() {
    githubUsernameController.dispose();
    super.onClose();
  }

  Future<void> _loadProfile() async {
    final user = _authController.currentUser.value;
    if (user != null) {
      try {
        isLoading.value = true;
        final profile = await _userRepo.getUserProfile(user.uid);
        userProfile.value = profile;
        
        if (profile != null && profile.githubUsername.isNotEmpty) {
          githubUsernameController.text = profile.githubUsername;
          _fetchGithubData(profile.githubUsername);
        }
      } catch (e) {
        Get.snackbar('Error', 'Failed to load profile');
      } finally {
        isLoading.value = false;
      }
    } else {
      isLoading.value = false;
    }
  }

  Future<void> syncGitHub() async {
    final username = githubUsernameController.text.trim();
    if (username.isEmpty) {
      Get.snackbar('Error', 'Please enter a GitHub username', backgroundColor: Colors.redAccent.withAlpha(230), colorText: Colors.white);
      return;
    }
    await _fetchGithubData(username);
    
    // Save to Firestore if fetch was successful and we have a user
    if (githubProfile.value != null && userProfile.value != null) {
      try {
        final updatedProfile = userProfile.value!.copyWith(githubUsername: username);
        await _userRepo.updateUserProfile(updatedProfile);
        userProfile.value = updatedProfile;
        Get.snackbar('Success', 'GitHub account synced successfully', backgroundColor: Colors.green.withAlpha(230), colorText: Colors.white);
      } catch (e) {
        Get.snackbar('Error', 'Failed to update profile with GitHub username', backgroundColor: Colors.redAccent.withAlpha(230), colorText: Colors.white);
      }
    }
  }

  Future<void> _fetchGithubData(String username) async {
    try {
      isGithubLoading.value = true;
      githubProfile.value = null;
      githubRepos.clear();
      
      final profile = await _githubRepo.fetchGitHubProfile(username);
      final repos = await _githubRepo.fetchUserRepositories(username);
      
      githubProfile.value = profile;
      githubRepos.assignAll(repos);
    } on GitHubException catch (e) {
      Get.snackbar('GitHub Error', e.message, backgroundColor: Colors.orangeAccent.withAlpha(230), colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Error', 'An unexpected error occurred: $e', backgroundColor: Colors.redAccent.withAlpha(230), colorText: Colors.white);
    } finally {
      isGithubLoading.value = false;
    }
  }

  void logout() {
    _authController.logout();
  }
}
