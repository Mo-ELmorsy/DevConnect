import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'profile_controller.dart';
import '../../widgets/contribution_graph.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final user = controller.user.value;
        if (user == null) return const Center(child: Text('User not found'));

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      'https://images.unsplash.com/photo-1555066931-4365d14bab8c?q=80&w=2070&auto=format&fit=crop',
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Theme.of(context).scaffoldBackgroundColor],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: NetworkImage(user.avatarUrl),
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () {},
                          child: const Text('Edit Profile'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(user.name, style: Theme.of(context).textTheme.headlineSmall),
                    Text('@${user.githubUsername}', style: TextStyle(color: Colors.grey[500])),
                    const SizedBox(height: 8),
                    Text(user.bio),
                    const SizedBox(height: 24),
                    _buildStats(user),
                    const SizedBox(height: 24),
                    _buildLanguageChart(),
                    const SizedBox(height: 24),
                    ContributionGraph(contributions: List.generate(365, (index) => index % 5 == 0 ? 10 : 0)),
                    const SizedBox(height: 24),
                    const Text('Pinned Repositories', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 12),
                    _buildReposGrid(),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStats(dynamic user) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _statItem('Posts', '24'),
        _statItem('Followers', user.followersCount.toString()),
        _statItem('Following', user.followingCount.toString()),
      ],
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildLanguageChart() {
    return AspectRatio(
      aspectRatio: 1.3,
      child: Card(
        color: const Color(0xFF161B22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('Top Languages', style: TextStyle(fontWeight: FontWeight.bold)),
              Expanded(
                child: PieChart(
                  PieChartData(
                    sections: [
                      PieChartSectionData(color: Colors.blue, value: 40, title: 'Dart', radius: 50),
                      PieChartSectionData(color: Colors.yellow, value: 30, title: 'JS', radius: 50),
                      PieChartSectionData(color: Colors.green, value: 20, title: 'Python', radius: 50),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReposGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.5,
      ),
      itemCount: controller.repos.length,
      itemBuilder: (context, index) {
        final repo = controller.repos[index];
        return Card(
          color: const Color(0xFF161B22),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(repo['name'], style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                const SizedBox(height: 4),
                Text(repo['description'] ?? '', style: const TextStyle(fontSize: 10), maxLines: 2),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.star_border, size: 12),
                    Text(' ${repo['stargazers_count']}', style: const TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
