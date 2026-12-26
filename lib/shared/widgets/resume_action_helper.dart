import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/external_link_helper.dart';
import '../../core/utils/resume_downloader.dart';
import '../../data/models/profile_data.dart';
import '../../data/sources/asset_availability_service.dart';
import 'primary_button.dart';

/// Triggers genuine PDF download when `assets/documents/sayan_banik_resume.pdf`
/// exists in the bundle; otherwise opens an honest dialog with upload instructions
/// and a direct email request button.
Future<void> handleResumeDownload({
  required BuildContext context,
  required ProfileData profile,
  required AssetAvailabilityService assets,
}) async {
  if (assets.exists(profile.resumeAssetPath)) {
    try {
      final ByteData data = await rootBundle.load(profile.resumeAssetPath);
      final Uint8List bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final bool downloaded = await triggerBinaryDownload(
        bytes: bytes,
        filename: profile.resumeDownloadFilename,
      );
      if (!context.mounted) return;
      if (downloaded || kIsWeb) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Downloading ${profile.resumeDownloadFilename}...'),
          ),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Resume found at ${profile.resumeAssetPath}. Browser download runs on web builds.',
          ),
        ),
      );
      return;
    } catch (_) {
      // Fall through to honest unavailable modal.
    }
  }

  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.electricBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        color: AppColors.electricBlue,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Resume PDF Pending Upload',
                        style: AppTypography.cardTitle(size: 18),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close),
                      tooltip: 'Close',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'No resume PDF has been bundled yet. To enable one-click downloads, place your latest PDF at:',
                  style: AppTypography.body(size: 14.5),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightBgMuted,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    border: Border.all(color: AppColors.lightBorder),
                  ),
                  child: SelectableText(
                    profile.resumeAssetPath,
                    style: AppTypography.monoLabel(
                      color: AppColors.lightTextPrimary,
                      size: 12,
                    ).copyWith(letterSpacing: 0.1),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Then rebuild and deploy (see docs/UPDATING_RESUME.md). Visitors can also request a copy directly via email.',
                  style: AppTypography.bodySmall(),
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    PortfolioButton(
                      label: 'Request via Email',
                      icon: Icons.mail_outline,
                      compact: true,
                      onPressed: () {
                        ExternalLinkHelper.openEmail(
                          address: profile.email,
                          subject: 'Resume Request — ${profile.fullName}',
                        );
                        Navigator.of(dialogContext).pop();
                      },
                    ),
                    PortfolioButton(
                      label: 'Close',
                      variant: PortfolioButtonVariant.lightOutline,
                      compact: true,
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
