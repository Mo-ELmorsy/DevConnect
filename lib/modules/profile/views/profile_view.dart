import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final profile = controller.userProfile.value;

        if (profile == null) {
          return const Center(
            child: Text('Profile not found or not logged in.'),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- Firestore Profile Data ---
              CircleAvatar(
                radius: 50,
                backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(50),
                child: Text(
                  profile.displayName.isNotEmpty ? profile.displayName[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 36),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                profile.displayName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                profile.email,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              
              // --- GitHub Sync Section ---
              const Divider(),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('GitHub Integration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.githubUsernameController,
                      decoration: const InputDecoration(
                        labelText: 'GitHub Username',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.code),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: controller.isGithubLoading.value ? null : controller.syncGitHub,
                    child: controller.isGithubLoading.value 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Sync'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // --- GitHub Profile Card ---
              if (controller.isGithubLoading.value && controller.githubProfile.value == null)
                 const Center(child: CircularProgressIndicator()),
                 
              if (controller.githubProfile.value != null) ...[
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            if (controller.githubProfile.value!.avatarUrl.isNotEmpty)
                              CircleAvatar(
                                radius: 30,
                                backgroundImage: NetworkImage(controller.githubProfile.value!.avatarUrl),
                              )
                            else
                              const CircleAvatar(radius: 30, child: Icon(Icons.person)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    controller.githubProfile.value!.name.isNotEmpty 
                                        ? controller.githubProfile.value!.name 
                                        : controller.githubProfile.value!.username,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '@${controller.githubProfile.value!.username}',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (controller.githubProfile.value!.bio.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(controller.githubProfile.value!.bio),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildGithubStat('Repos', controller.githubProfile.value!.publicRepos),
                            _buildGithubStat('Followers', controller.githubProfile.value!.followers),
                            _buildGithubStat('Following', controller.githubProfile.value!.following),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // --- GitHub Repositories List ---
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Latest Repositories', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                const SizedBox(height: 12),
                if (controller.githubRepos.isEmpty)
                  const Text('No repositories found.', style: TextStyle(color: Colors.grey))
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.githubRepos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final repo = controller.githubRepos[index];
                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        child: ListTile(
                          title: Text(repo.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (repo.description.isNotEmpty)
                                Text(repo.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  if (repo.language.isNotEmpty) ...[
                                    const Icon(Icons.circle, size: 10, color: Colors.blueAccent),
                                    const SizedBox(width: 4),
                                    Text(repo.language, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    const SizedBox(width: 12),
                                  ],
                                  const Icon(Icons.star_border, size: 14, color: Colors.grey),
                                  const SizedBox(width: 2),
                                  Text('${repo.stars}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  const SizedBox(width: 12),
                                  const Icon(Icons.fork_right, size: 14, color: Colors.grey),
                                  const SizedBox(width: 2),
                                  Text('${repo.forks}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildGithubStat(String label, int count) {
    return Column(
      children: [
        Text(count.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
