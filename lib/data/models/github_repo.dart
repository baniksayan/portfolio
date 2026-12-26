/// Manually maintained public GitHub repository metadata loaded from
/// `assets/data/github_repos.json` so zero API tokens or fabricated stats are used.
class GithubRepo {
  const GithubRepo({
    required this.name,
    required this.url,
    required this.language,
    required this.updatedAt,
    this.description,
    this.stars = 0,
    this.forks = 0,
    this.topics = const <String>[],
    this.category = 'Application',
  });

  final String name;
  final String url;
  final String language;
  final String updatedAt;
  final String? description;
  final int stars;
  final int forks;
  final List<String> topics;
  final String category;

  factory GithubRepo.fromJson(Map<String, dynamic> json) {
    return GithubRepo(
      name: (json['name'] as String?) ?? '',
      url: (json['url'] as String?) ?? '',
      language: (json['language'] as String?) ?? 'Code',
      updatedAt: (json['updatedAt'] as String?) ?? '',
      description: json['description'] as String?,
      stars: (json['stars'] as int?) ?? 0,
      forks: (json['forks'] as int?) ?? 0,
      topics: (json['topics'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .toList(growable: false),
      category: (json['category'] as String?) ?? 'Application',
    );
  }
}
