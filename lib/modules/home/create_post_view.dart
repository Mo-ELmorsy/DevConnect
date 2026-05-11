import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'create_post_controller.dart';

class CreatePostView extends GetView<CreatePostController> {
  const CreatePostView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Post'),
        actions: [
          Obx(() => TextButton(
            onPressed: controller.isSubmitting.value ? null : controller.submitPost,
            child: const Text('Post', style: TextStyle(fontWeight: FontWeight.bold)),
          )),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller.contentController,
              maxLines: null,
              decoration: const InputDecoration(
                hintText: "What's on your mind?",
                border: InputBorder.none,
              ),
            ),
            const Divider(),
            _buildCodeEditor(),
            const Divider(),
            _buildTagInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.code, size: 20),
            const SizedBox(width: 8),
            const Text('Code Snippet'),
            const Spacer(),
            Obx(() => DropdownButton<String>(
              value: controller.selectedLanguage.value,
              items: controller.languages.map((lang) => DropdownMenuItem(
                value: lang,
                child: Text(lang),
              )).toList(),
              onChanged: (val) => controller.selectedLanguage.value = val!,
            )),
          ],
        ),
        TextField(
          controller: controller.codeController,
          maxLines: 10,
          style: const TextStyle(fontFamily: 'FiraCode', fontSize: 13),
          decoration: InputDecoration(
            hintText: '// Paste your code here',
            fillColor: const Color(0xFF161B22),
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildTagInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tags (max 5)'),
        Obx(() => Wrap(
          spacing: 8,
          children: [
            ...controller.tags.map((tag) => Chip(
              label: Text(tag),
              onDeleted: () => controller.tags.remove(tag),
            )),
            ActionChip(
              label: const Icon(Icons.add, size: 16),
              onPressed: () {
                // Show dialog to add tag
              },
            ),
          ],
        )),
      ],
    );
  }
}
