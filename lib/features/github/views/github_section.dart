import 'package:flutter/material.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_link_helper.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/github_repo.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/tag_pill.dart';

/// Displays verified public personal GitHub repositories loaded from
/// `assets/data/github_repos.json` — zero exposed API tokens or fake stats.
///
/// Confidential company products (ServiceWorks, WhizEats Pro) are excluded.
class GithubSection extends StatelessWidget {
  const GithubSection({
    super.key,
    required this.profileUrl,
    required this.handle,
    required this.repositories,
  });

  final String profileUrl;
  final String handle;
  final List<GithubRepo> repositories;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    return Container(
      width: double.infinity,
      color: AppColors.lightBg,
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
              SectionHeader(
                eyebrow: 'Open Source & GitHub',
                title: 'Verified public repositories.',
                subtitle:
                    'Selected personal, business, and academic repositories from $handle. Company proprietary products are excluded.',
                trailing: PortfolioButton(
                  label: 'Visit GitHub Profile',
                  icon: Icons.open_in_new_rounded,
                  variant: PortfolioButtonVariant.lightOutline,
                  compact: true,
                  onPressed: () => ExternalLinkHelper.openUrl(profileUrl),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final int cols = constraints.maxWidth >= 1060
                      ? 3
                      : constraints.maxWidth >= 660
                          ? 2
                          : 1;
                  const double gap = 18;
                  final double cardWidth =
                      (constraints.maxWidth - gap * (cols - 1)) / cols;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final GithubRepo repo in repositories)
                        SizedBox(
                          width: cardWidth,
                          child: _RepoCard(repo: repo),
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

class _RepoCard extends StatefulWidget {
  const _RepoCard({required this.repo});

  final GithubRepo repo;

  @override
  State<_RepoCard> createState() => _RepoCardState();
}

class _RepoCardState extends State<_RepoCard> {
  bool _hovered = false;

  Color _langColor(String language) {
    return switch (language.toLowerCase()) {
      'dart' => const Color(0xFF00B4AB),
      'html' => const Color(0xFFE34C26),
      'javascript' => const Color(0xFFD4A017),
      'java' => const Color(0xFFB07219),
      'c++' => const Color(0xFFF34B7D),
      'c' => const Color(0xFF555555),
      _ => AppColors.electricBlue,
    };
  }

  @override
  Widget build(BuildContext context) {
    final GithubRepo repo = widget.repo;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => ExternalLinkHelper.openUrl(repo.url),
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: _hovered ? Colors.white : AppColors.lightBgAlt,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd + 2),
            border: Border.all(
              color: _hovered
                  ? AppColors.electricBlue.withValues(alpha: 0.42)
                  : AppColors.lightBorder,
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.folder_outlined,
                    size: 18,
                    color: AppColors.electricBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      repo.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle(size: 15.5),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_outward_rounded,
                    size: 16,
                    color: AppColors.lightTextMuted,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                repo.description ?? 'Public ${repo.language} repository.',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall().copyWith(
                  color: AppColors.lightTextSecondary,
                  fontSize: 13.5,
                ),
              ),
              if (repo.topics.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm + 2),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final String topic in repo.topics.take(3))
                      TagPill(label: topic, compact: true, mono: true),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              const Divider(color: AppColors.lightBorder, height: 1),
              const SizedBox(height: AppSpacing.sm + 2),
              Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: _langColor(repo.language),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    repo.language,
                    style: AppTypography.bodySmall().copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.lightTextPrimary,
                      fontSize: 12.5,
                    ),
                  ),
                  if (repo.stars > 0) ...[
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.star_border_rounded,
                      size: 14,
                      color: AppColors.lightTextMuted,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${repo.stars}',
                      style: AppTypography.bodySmall().copyWith(fontSize: 12),
                    ),
                  ],
                  if (repo.forks > 0) ...[
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.call_split_rounded,
                      size: 14,
                      color: AppColors.lightTextMuted,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${repo.forks}',
                      style: AppTypography.bodySmall().copyWith(fontSize: 12),
                    ),
                  ],
                  const Spacer(),
                  if (repo.updatedAt.isNotEmpty)
                    Text(
                      repo.updatedAt,
                      style: AppTypography.monoLabel(
                        color: AppColors.lightTextMuted,
                        size: 10.5,
                      ).copyWith(letterSpacing: 0.2),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
