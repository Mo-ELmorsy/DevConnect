import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/post_service.dart';
import '../../services/github_service.dart';
import '../../models/post_model.dart';

class CreatePostController extends GetxController {
  final PostService _postService = Get.find<PostService>();
  final GitHubService _githubService = Get.find<GitHubService>();

  final contentController = TextEditingController();
  final codeController = TextEditingController();
  
  final RxString selectedLanguage = 'dart'.obs;
  final RxList<String> tags = <String>[].obs;
  final Rx<Map<String, dynamic>?> selectedRepo = Rx<Map<String, dynamic>?>(null);
  final RxBool isSubmitting = false.obs;

  final List<String> languages = ['dart', 'javascript', 'python', 'go', 'rust', 'java', 'cpp'];

  Future<void> submitPost() async {
    if (contentController.text.isEmpty) return;

    isSubmitting.value = true;
    try {
      final post = PostModel(
        id: '', // Firestore will generate
        authorId: 'CURRENT_USER_ID',
        authorName: 'User Name',
        authorAvatar: 'Avatar URL',
        type: selectedRepo.value != null ? PostType.repository : (codeController.text.isNotEmpty ? PostType.text : PostType.text),
        content: contentController.text,
        codeSnippet: codeController.text.isNotEmpty 
          ? {'language': selectedLanguage.value, 'code': codeController.text} 
          : null,
        repoCard: selectedRepo.value,
        tags: tags,
        createdAt: DateTime.now(),
      );

      await _postService.createPost(post);
      Get.back();
    } catch (e) {
      Get.snackbar('Error', 'Failed to create post');
    } finally {
      isSubmitting.value = false;
    }
  }

  void addTag(String tag) {
    if (tags.length < 5 && !tags.contains(tag)) {
      tags.add(tag);
    }
  }
}
