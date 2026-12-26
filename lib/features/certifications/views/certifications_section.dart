import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_link_helper.dart';
import '../../../core/widgets/portfolio_image.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/certification.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../../../shared/widgets/image_lightbox_dialog.dart';
import '../../../shared/widgets/tag_pill.dart';

/// Displays verified certifications with optional certificate image/PDF slots.
///
/// Never fabricates credential URLs.
class CertificationsSection extends StatelessWidget {
  const CertificationsSection({
    super.key,
    required this.certifications,
    required this.assets,
  });

  final List<Certification> certifications;
  final AssetAvailabilityService assets;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    return Container(
      width: double.infinity,
      color: AppColors.lightBgAlt,
      padding: EdgeInsets.symmetric(
        horizontal: AppBreakpoints.horizontalPadding(width),
        vertical: AppSpacing.sectionVertical(width),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                eyebrow: 'Certifications',
                title: 'Verified courses and continuous learning.',
                subtitle:
                    'Certificate scans or PDFs can be added later under assets/certificates/ without changing this layout.',
              ),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final int cols = constraints.maxWidth >= 820 ? 2 : 1;
                  const double gap = 20;
                  final double cardWidth =
                      (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final Certification cert in certifications)
                        SizedBox(
                          width: cardWidth,
                          child: _CertificationCard(
                            cert: cert,
                            assets: assets,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CertificationCard extends StatelessWidget {
  const _CertificationCard({
    required this.cert,
    required this.assets,
  });

  final Certification cert;
  final AssetAvailabilityService assets;

  @override
  Widget build(BuildContext context) {
    final String path = cert.assetPath ?? 'assets/certificates/${cert.id}.png';
    final String filename = path.split('/').last;
    final String? validUrl = cert.validCredentialUrl;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Optional certificate scan preview
          InkWell(
            onTap: () => ImageLightboxDialog.show(
              context: context,
              initialIndex: 0,
              assets: assets,
              items: <LightboxMediaEntry>[
                LightboxMediaEntry(
                  title: cert.title,
                  subtitle: cert.issuer,
                  assetPath: path,
                  expectedFilename: filename,
                  recommendedDimensions: cert.recommendedDimensions,
                  aspectRatio: 1.414,
                  deviceType: 'certificate',
                  orientation: 'landscape',
                  wireframeKind: 'certificate',
                  description: cert.credentialId != null
                      ? 'Credential ID: ${cert.credentialId}'
                      : 'Upload scanned certificate under $path',
                ),
              ],
            ),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusLg - 1),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              child: AspectRatio(
                aspectRatio: 2.1,
                child: PortfolioImage(
                  assets: assets,
                  assetPath: path,
                  title: cert.title,
                  expectedFilename: filename,
                  recommendedDimensions: cert.recommendedDimensions,
                  categoryLabel: 'Certificate · Optional',
                  wireframeKind: 'certificate',
                  aspectRatio: 1.414,
                  compact: true,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    TagPill(
                      label: cert.issuer,
                      compact: true,
                      backgroundColor:
                          AppColors.electricBlue.withValues(alpha: 0.08),
                      borderColor:
                          AppColors.electricBlue.withValues(alpha: 0.22),
                      textColor: AppColors.electricBlue,
                    ),
                    if (cert.issuedDate != null && cert.issuedDate!.isNotEmpty)
                      TagPill(
                        label: 'Issued ${cert.issuedDate}',
                        compact: true,
                        mono: true,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  cert.title,
                  style: AppTypography.cardTitle(size: 18),
                ),
                if (cert.credentialId != null &&
                    cert.credentialId!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightBgAlt,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      border: Border.all(color: AppColors.lightBorder),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            'ID: ${cert.credentialId}',
                            style: AppTypography.monoLabel(
                              color: AppColors.lightTextSecondary,
                              size: 11,
                            ).copyWith(letterSpacing: 0.2),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copy credential ID',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: cert.credentialId!),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text('Credential ID copied.'),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 15,
                            color: AppColors.lightTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (validUrl != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    onPressed: () => ExternalLinkHelper.openUrl(validUrl),
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('Verify Credential'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
