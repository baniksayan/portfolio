/// Categorized technical skill group loaded from `assets/data/skills.json`.
///
/// Intentionally omits arbitrary percentage bars.
class SkillCategory {
  const SkillCategory({
    required this.id,
    required this.title,
    required this.iconKey,
    required this.description,
    required this.skills,
  });

  final String id;
  final String title;
  final String iconKey;
  final String description;
  final List<String> skills;

  factory SkillCategory.fromJson(Map<String, dynamic> json) {
    return SkillCategory(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      iconKey: (json['iconKey'] as String?) ?? 'code',
      description: (json['description'] as String?) ?? '',
      skills: (json['skills'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .toList(growable: false),
    );
  }
}
