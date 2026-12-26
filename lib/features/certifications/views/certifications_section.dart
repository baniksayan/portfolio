import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_link_helper.dart';
import '../../../core/widgets/equal_height_grid.dart';
import '../../../core/widgets/portfolio_image.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/certification.dart';
import '../../../data/sources/asset_availability_service.dart';
import '../../../shared/widgets/image_lightbox_dialog.dart';
import '../../../shared/widgets/tag_pill.dart';

/// Displays verified certifications in an equal-height grid without leaking
/// developer folder paths or upload instructions to visitors.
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
                    'Completed courses across Flutter development, web fundamentals, generative AI, and workplace productivity.',
              ),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final int cols = constraints.maxWidth >= 820 ? 2 : 1;
                  return EqualHeightGrid(
                    maxColumns: cols,
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      for (final Certification cert in certifications)
                        _CertificationCard(
                          cert: cert,
                          assets: assets,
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

class _CertificationCard extends StatefulWidget {
  const _CertificationCard({
    required this.cert,
    required this.assets,
  });

  final Certification cert;
  final AssetAvailabilityService assets;

  @override
  State<_CertificationCard> createState() => _CertificationCardState();
}

class _CertificationCardState extends State<_CertificationCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final Certification cert = widget.cert;
    final String path = cert.assetPath ?? 'assets/certificates/${cert.id}.png';
    final String filename = path.split('/').last;
    final String? validUrl = cert.validCredentialUrl;
    final bool hasAsset = widget.assets.exists(path);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: _focused ? AppColors.focusRingLight : AppColors.lightBorder,
          width: _focused ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasAsset)
            Material(
              color: Colors.transparent,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSpacing.radiusLg - 1),
              ),
              child: InkWell(
                onTap: () => ImageLightboxDialog.show(
                  context: context,
                  initialIndex: 0,
                  assets: widget.assets,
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
                          : 'Issued by ${cert.issuer}',
                    ),
                  ],
                ),
                onFocusChange: (f) => setState(() => _focused = f),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.radiusLg - 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                  child: AspectRatio(
                    aspectRatio: 2.1,
                    child: PortfolioImage(
                      assets: widget.assets,
                      assetPath: path,
                      title: cert.title,
                      expectedFilename: filename,
                      recommendedDimensions: cert.recommendedDimensions,
                      categoryLabel: 'Verified Credential',
                      wireframeKind: 'certificate',
                      aspectRatio: 1.414,
                      compact: true,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            )
          else
            // Sleek editorial certificate header banner (no awkward empty upload box)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF3F6FB),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.radiusLg - 1),
                ),
                border: Border(
                  bottom: BorderSide(color: AppColors.lightBorder),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.electricBlue.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.electricBlue.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const Icon(
                      Icons.workspace_premium_outlined,
                      size: 20,
                      color: AppColors.electricBlueStrong,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Text(
                          cert.issuer,
                          style: AppTypography.label(
                            color: AppColors.lightTextPrimary,
                          ).copyWith(fontSize: 14),
                        ),
                        const TagPill(
                          label: 'Credential',
                          compact: true,
                          mono: true,
                          backgroundColor: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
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
                    if (hasAsset)
                      TagPill(
                        label: cert.issuer,
                        compact: true,
                        backgroundColor:
                            AppColors.electricBlue.withValues(alpha: 0.08),
                        borderColor:
                            AppColors.electricBlue.withValues(alpha: 0.22),
                        textColor: AppColors.electricBlueStrong,
                      ),
                    if (cert.issuedDate != null &&
                        cert.issuedDate!.isNotEmpty)
                      TagPill(
                        label: 'Issued ${cert.issuedDate}',
                        compact: true,
                        mono: true,
                      ),
                  ],
                ),
                if (cert.issuedDate != null && cert.issuedDate!.isNotEmpty)
                  const SizedBox(height: AppSpacing.sm),
                Text(
                  cert.title,
                  style: AppTypography.cardTitle(size: 18),
                ),
                if (cert.credentialId != null &&
                    cert.credentialId!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightBgAlt,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusSm),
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
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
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
                  Semantics(
                    link: true,
                    child: TextButton.icon(
                      onPressed: () => ExternalLinkHelper.openUrl(validUrl),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Verify Credential'),
                    ),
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
