/// Typed metadata for personal branding, hero content, about narrative,
/// and contact links loaded from `assets/data/profile.json`.
class ProfileData {
  const ProfileData({
    required this.fullName,
    required this.initials,
    required this.title,
    required this.location,
    required this.experienceStartDate,
    required this.heroHeadline,
    required this.heroSubtitle,
    required this.animatedRoles,
    required this.aboutParagraphs,
    required this.technicalInterests,
    required this.developmentPhilosophy,
    required this.careerTimeline,
    required this.email,
    required this.githubUrl,
    required this.githubHandle,
    required this.linkedinUrl,
    required this.linkedinHandle,
    required this.resumeAssetPath,
    required this.resumeDownloadFilename,
    required this.portraitAssetPath,
    required this.portraitFallbackPaths,
    required this.aboutImageAssetPath,
    required this.contactHeadline,
    required this.contactSubtitle,
    this.socialLinksNote,
  });

  final String fullName;
  final String initials;
  final String title;
  final String location;
  final DateTime experienceStartDate;
  final String heroHeadline;
  final String heroSubtitle;
  final List<String> animatedRoles;
  final List<String> aboutParagraphs;
  final List<String> technicalInterests;
  final List<String> developmentPhilosophy;
  final List<CareerMilestone> careerTimeline;
  final String email;
  final String githubUrl;
  final String githubHandle;
  final String linkedinUrl;
  final String linkedinHandle;
  final String resumeAssetPath;
  final String resumeDownloadFilename;
  final String portraitAssetPath;
  final List<String> portraitFallbackPaths;
  final String aboutImageAssetPath;
  final String contactHeadline;
  final String contactSubtitle;
  final String? socialLinksNote;

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    final String startRaw = (json['experienceStartDate'] as String?) ?? '2025-06-01';
    final DateTime startDate = DateTime.tryParse(startRaw) ?? DateTime(2025, 6, 1);

    return ProfileData(
      fullName: (json['fullName'] as String?) ?? 'Sayan Banik',
      initials: (json['initials'] as String?) ?? 'SB',
      title: (json['title'] as String?) ?? 'Flutter Developer | UI/UX Engineer',
      location: (json['location'] as String?) ?? 'Kolkata, West Bengal, India',
      experienceStartDate: startDate,
      heroHeadline: (json['heroHeadline'] as String?) ??
          'Building Digital Experiences That Make an Impact.',
      heroSubtitle: (json['heroSubtitle'] as String?) ?? '',
      animatedRoles: _stringList(json['animatedRoles']),
      aboutParagraphs: _stringList(json['aboutParagraphs']),
      technicalInterests: _stringList(json['technicalInterests']),
      developmentPhilosophy: _stringList(json['developmentPhilosophy']),
      careerTimeline: (json['careerTimeline'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(CareerMilestone.fromJson)
          .toList(growable: false),
      email: (json['email'] as String?) ?? '',
      githubUrl: (json['githubUrl'] as String?) ?? '',
      githubHandle: (json['githubHandle'] as String?) ?? '',
      linkedinUrl: (json['linkedinUrl'] as String?) ?? '',
      linkedinHandle: (json['linkedinHandle'] as String?) ?? '',
      resumeAssetPath: (json['resumeAssetPath'] as String?) ??
          'assets/documents/sayan_banik_resume.pdf',
      resumeDownloadFilename:
          (json['resumeDownloadFilename'] as String?) ?? 'Sayan_Banik_Resume.pdf',
      portraitAssetPath: (json['portraitAssetPath'] as String?) ??
          'assets/images/profile/portrait.jpg',
      portraitFallbackPaths: _stringList(json['portraitFallbackPaths']),
      aboutImageAssetPath: (json['aboutImageAssetPath'] as String?) ??
          'assets/images/about/workspace.jpg',
      contactHeadline: (json['contactHeadline'] as String?) ??
          "Have an idea? Let's build something great.",
      contactSubtitle: (json['contactSubtitle'] as String?) ?? '',
      socialLinksNote: json['socialLinksNote'] as String?,
    );
  }
}

class CareerMilestone {
  const CareerMilestone({
    required this.period,
    required this.title,
    required this.description,
  });

  final String period;
  final String title;
  final String description;

  factory CareerMilestone.fromJson(Map<String, dynamic> json) {
    return CareerMilestone(
      period: (json['period'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
    );
  }
}

List<String> _stringList(Object? value) {
  if (value is List<dynamic>) {
    return value.whereType<String>().toList(growable: false);
  }
  return const <String>[];
}
