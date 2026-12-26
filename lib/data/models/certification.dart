/// Certification entry loaded from `assets/data/certifications.json`.
class Certification {
  const Certification({
    required this.id,
    required this.title,
    required this.issuer,
    this.issuedDate,
    this.credentialId,
    this.credentialUrl,
    this.assetPath,
    this.recommendedDimensions = '1600 × 1131 px',
  });

  final String id;
  final String title;
  final String issuer;
  final String? issuedDate;
  final String? credentialId;
  final String? credentialUrl;
  final String? assetPath;
  final String recommendedDimensions;

  String? get validCredentialUrl {
    final String? trimmed = credentialUrl?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  factory Certification.fromJson(Map<String, dynamic> json) {
    return Certification(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      issuer: (json['issuer'] as String?) ?? '',
      issuedDate: json['issuedDate'] as String?,
      credentialId: json['credentialId'] as String?,
      credentialUrl: json['credentialUrl'] as String?,
      assetPath: json['assetPath'] as String?,
      recommendedDimensions:
          (json['recommendedDimensions'] as String?) ?? '1600 × 1131 px',
    );
  }
}
