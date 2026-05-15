import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../data/models/post_model.dart';
import '../../chat/controllers/chat_controller.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/dracula.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DevConnect Feed'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.posts.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.feed_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No posts yet. Start connecting!'),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.posts.length,
          separatorBuilder: (_, __) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            return _buildPostCard(controller.posts[index], context);
          },
        );
      }),
    );
  }

  Widget _buildPostCard(PostModel post, BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(50),
                  child: Text(post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : '?'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          _buildTypeBadge(post.type),
                        ],
                      ),
                      if (post.createdAt != null)
                        Text(
                          timeago.format(post.createdAt!),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Content
            if (post.content.isNotEmpty) ...[
              Text(
                post.content,
                style: post.type == 'question' 
                    ? const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                    : null,
              ),
              const SizedBox(height: 12),
            ],
            
            // Code Snippet (Backward compatibility + new codeSnippetData)
            if (post.type == 'code' || post.codeSnippet.isNotEmpty) ...[
              _buildCodeSnippet(post),
              const SizedBox(height: 12),
            ],
            
            // Repo Showcase
            if (post.type == 'repoShowcase' && post.repoCard != null) ...[
              _buildRepoCard(post.repoCard!),
              const SizedBox(height: 12),
            ],
            
            // Tags
            if (post.tags.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                children: post.tags.map((tag) => Chip(
                  label: Text('#$tag', style: const TextStyle(fontSize: 12)),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                )).toList(),
              ),
              const SizedBox(height: 12),
            ],
            
            // Interaction Buttons Placeholder
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInteractionButton(Icons.thumb_up_alt_outlined, '${post.likesCount}'),
                _buildInteractionButton(
                  post.type == 'question' ? Icons.question_answer_outlined : Icons.comment_outlined, 
                  '${post.type == 'question' ? post.answersCount : post.commentsCount}',
                ),
                _buildInteractionButton(Icons.chat_bubble_outline, 'Msg', onTap: () {
                  if (post.authorId != Get.find<ChatController>().currentUserId) {
                    Get.find<ChatController>().openChatWithUser(post.authorId);
                  }
                }),
                _buildInteractionButton(Icons.share_outlined, ''),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeBadge(String type) {
    if (type == 'text') return const SizedBox.shrink();
    
    IconData icon;
    Color color;
    String label;
    
    switch (type) {
      case 'code':
        icon = Icons.code;
        color = Colors.blueAccent;
        label = 'Snippet';
        break;
      case 'repoShowcase':
        icon = Icons.book;
        color = Colors.green;
        label = 'Repository';
        break;
      case 'question':
        icon = Icons.help_outline;
        color = Colors.orange;
        label = 'Question';
        break;
      default:
        return const SizedBox.shrink();
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withAlpha(100)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCodeSnippet(PostModel post) {
    String code = post.codeSnippetData != null ? post.codeSnippetData!['code'] ?? post.codeSnippet : post.codeSnippet;
    String lang = post.codeSnippetData != null ? post.codeSnippetData!['language'] ?? 'dart' : 'dart';
    
    if (code.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF282A36), // Dracula background
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
            ),
            child: Text(lang.toUpperCase(), style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: HighlightView(
              code,
              language: lang,
              theme: draculaTheme,
              padding: EdgeInsets.zero,
              textStyle: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRepoCard(Map<String, dynamic> repo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.book, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(repo['name'] ?? 'Repository', style: const TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
          if (repo['description'] != null && repo['description'].toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(repo['description'], style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              if (repo['language'] != null && repo['language'].toString().isNotEmpty) ...[
                const Icon(Icons.circle, size: 10, color: Colors.blueAccent),
                const SizedBox(width: 4),
                Text(repo['language'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(width: 12),
              ],
              if (repo['stars'] != null && repo['stars'] > 0) ...[
                const Icon(Icons.star_border, size: 14, color: Colors.grey),
                const SizedBox(width: 2),
                Text('${repo['stars']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(width: 12),
              ],
              if (repo['forks'] != null && repo['forks'] > 0) ...[
                const Icon(Icons.fork_right, size: 14, color: Colors.grey),
                const SizedBox(width: 2),
                Text('${repo['forks']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionButton(IconData icon, String label, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ],
          ],
        ),
      ),
    );
  }
}
