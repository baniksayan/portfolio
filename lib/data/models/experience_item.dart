/// Typed model representing a professional role in `assets/data/experience.json`.
class ExperienceItem {
  const ExperienceItem({
    required this.id,
    required this.company,
    required this.role,
    required this.employmentType,
    required this.workMode,
    required this.location,
    required this.duration,
    required this.summary,
    required this.responsibilities,
    required this.technologies,
    required this.associatedProjectIds,
    this.isCurrent = false,
  });

  final String id;
  final String company;
  final String role;
  final String employmentType;
  final String workMode;
  final String location;
  final String duration;
  final String summary;
  final List<String> responsibilities;
  final List<String> technologies;
  final List<String> associatedProjectIds;
  final bool isCurrent;

  factory ExperienceItem.fromJson(Map<String, dynamic> json) {
    return ExperienceItem(
      id: (json['id'] as String?) ?? '',
      company: (json['company'] as String?) ?? '',
      role: (json['role'] as String?) ?? '',
      employmentType: (json['employmentType'] as String?) ?? '',
      workMode: (json['workMode'] as String?) ?? '',
      location: (json['location'] as String?) ?? '',
      duration: (json['duration'] as String?) ?? '',
      summary: (json['summary'] as String?) ?? '',
      responsibilities: (json['responsibilities'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .toList(growable: false),
      technologies: (json['technologies'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .toList(growable: false),
      associatedProjectIds:
          (json['associatedProjectIds'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<String>()
              .toList(growable: false),
      isCurrent: (json['isCurrent'] as bool?) ?? false,
    );
  }
}
