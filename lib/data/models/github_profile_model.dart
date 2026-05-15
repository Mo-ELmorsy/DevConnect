class GitHubProfileModel {
  final String username;
  final String name;
  final String avatarUrl;
  final String bio;
  final String company;
  final String location;
  final String blog;
  final int publicRepos;
  final int followers;
  final int following;
  final String htmlUrl;

  GitHubProfileModel({
    required this.username,
    required this.name,
    required this.avatarUrl,
    required this.bio,
    required this.company,
    required this.location,
    required this.blog,
    required this.publicRepos,
    required this.followers,
    required this.following,
    required this.htmlUrl,
  });

  factory GitHubProfileModel.fromJson(Map<String, dynamic> json) {
    return GitHubProfileModel(
      username: json['login'] ?? '',
      name: json['name'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      bio: json['bio'] ?? '',
      company: json['company'] ?? '',
      location: json['location'] ?? '',
      blog: json['blog'] ?? '',
      publicRepos: json['public_repos'] ?? 0,
      followers: json['followers'] ?? 0,
      following: json['following'] ?? 0,
      htmlUrl: json['html_url'] ?? '',
    );
  }
}
