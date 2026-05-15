import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/create_post_controller.dart';

class CreatePostView extends GetView<CreatePostController> {
  const CreatePostView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Post'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Post Type Selector
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'text', icon: Icon(Icons.text_fields), label: Text('Text', style: TextStyle(fontSize: 11))),
                ButtonSegment(value: 'code', icon: Icon(Icons.code), label: Text('Code', style: TextStyle(fontSize: 11))),
                ButtonSegment(value: 'repoShowcase', icon: Icon(Icons.book), label: Text('Repo', style: TextStyle(fontSize: 11))),
                ButtonSegment(value: 'question', icon: Icon(Icons.help_outline), label: Text('Q&A', style: TextStyle(fontSize: 11))),
              ],
              selected: {controller.selectedPostType.value},
              onSelectionChanged: (Set<String> newSelection) {
                controller.setPostType(newSelection.first);
              },
            ),
            const SizedBox(height: 24),
            
            // Content Input
            TextField(
              controller: controller.contentController,
              maxLines: controller.selectedPostType.value == 'text' || controller.selectedPostType.value == 'question' ? 6 : 2,
              decoration: InputDecoration(
                labelText: controller.selectedPostType.value == 'question' ? 'What is your question?' : 'What\'s on your mind?',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            
            // Code Input
            if (controller.selectedPostType.value == 'code') ...[
              DropdownButton<String>(
                value: controller.codeLanguageController.text.isNotEmpty ? controller.codeLanguageController.text : 'dart',
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: 'dart', child: Text('Dart')),
                  DropdownMenuItem(value: 'python', child: Text('Python')),
                  DropdownMenuItem(value: 'javascript', child: Text('JavaScript')),
                  DropdownMenuItem(value: 'html', child: Text('HTML')),
                  DropdownMenuItem(value: 'css', child: Text('CSS')),
                  DropdownMenuItem(value: 'json', child: Text('JSON')),
                ],
                onChanged: (val) {
                  if (val != null) controller.codeLanguageController.text = val;
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller.codeSnippetController,
                maxLines: 8,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'Code Snippet',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.black12,
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            // Repo Showcase Input
            if (controller.selectedPostType.value == 'repoShowcase') ...[
              TextField(
                controller: controller.repoUrlController,
                decoration: const InputDecoration(
                  labelText: 'GitHub Repository URL',
                  hintText: 'https://github.com/username/repo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.link),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller.repoNameController,
                decoration: const InputDecoration(
                  labelText: 'Repository Name (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller.repoDescController,
                decoration: const InputDecoration(
                  labelText: 'Short Description (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Tags Input
            TextField(
              controller: controller.tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags (comma separated, max 5)',
                hintText: 'e.g. flutter, dart, web',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.tag),
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: controller.isLoading.value ? null : controller.submitPost,
                child: controller.isLoading.value
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Post', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        )),
      ),
    );
  }
}
