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
/// exists in the bundle; otherwise opens a polished recruiter-facing dialog
/// offering an email request or LinkedIn profile link without leaking internal paths.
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
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Resume PDF download is supported in web browsers.'),
        ),
      );
      return;
    } catch (_) {
      // Fall through to clean visitor-facing request modal.
    }
  }

  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(dialogContext).pop(),
        },
        child: Focus(
          autofocus: true,
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: 'Request latest resume dialog',
            child: Dialog(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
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
                              color:
                                  AppColors.electricBlue.withValues(alpha: 0.1),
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
                              'Request Latest Resume',
                              style: AppTypography.cardTitle(size: 19),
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
                        'My latest resume PDF is available on request. Email me directly and I will gladly share an up-to-date copy, or view my full experience on LinkedIn.',
                        style: AppTypography.body(size: 14.5),
                      ),
                      if (kDebugMode) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Debug: place PDF at ${profile.resumeAssetPath}',
                          style: AppTypography.monoLabel(
                            color: AppColors.lightTextMuted,
                            size: 10.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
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
                            label: 'View LinkedIn',
                            icon: Icons.open_in_new_rounded,
                            variant: PortfolioButtonVariant.lightOutline,
                            compact: true,
                            onPressed: () {
                              ExternalLinkHelper.openUrl(profile.linkedinUrl);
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
            ),
          ),
        ),
      );
    },
  );
}
