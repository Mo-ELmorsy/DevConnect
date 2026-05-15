class GitHubRepoModel {
  final String name;
  final String description;
  final String htmlUrl;
  final String language;
  final int stars;
  final int forks;
  final DateTime? updatedAt;

  GitHubRepoModel({
    required this.name,
    required this.description,
    required this.htmlUrl,
    required this.language,
    required this.stars,
    required this.forks,
    required this.updatedAt,
  });

  factory GitHubRepoModel.fromJson(Map<String, dynamic> json) {
    return GitHubRepoModel(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      htmlUrl: json['html_url'] ?? '',
      language: json['language'] ?? '',
      stars: json['stargazers_count'] ?? 0,
      forks: json['forks_count'] ?? 0,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }
}
