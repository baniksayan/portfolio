import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_breakpoints.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/external_link_helper.dart';
import '../../../core/widgets/section_header.dart';
import '../../../data/models/profile_data.dart';
import '../../../shared/widgets/primary_button.dart';

/// Dark closing contact band symmetrically bookending the hero section.
///
/// Uses an honest `mailto:` composer rather than pretending to submit to a
/// nonexistent backend.
class ContactSection extends StatefulWidget {
  const ContactSection({
    super.key,
    required this.profile,
    required this.onDownloadResume,
  });

  final ProfileData profile;
  final VoidCallback onDownloadResume;

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _composeEmail() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final String name = _nameController.text.trim();
    final String subject = _subjectController.text.trim().isEmpty
        ? 'Portfolio Inquiry from $name'
        : _subjectController.text.trim();
    final String body = 'Hi ${widget.profile.fullName},\n\n'
        '${_messageController.text.trim()}\n\n'
        'Best regards,\n$name';

    ExternalLinkHelper.openEmail(
      address: widget.profile.email,
      subject: subject,
      body: body,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Opening your email client with the prepared message draft.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= 920;

    return Container(
      width: double.infinity,
      color: AppColors.darkBg,
      padding: EdgeInsets.fromLTRB(
        AppBreakpoints.horizontalPadding(width),
        AppSpacing.sectionVertical(width),
        AppBreakpoints.horizontalPadding(width),
        AppSpacing.xxl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxContentWidth,
          ),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _ContactInfoColumn(
                        profile: widget.profile,
                        onDownloadResume: widget.onDownloadResume,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxl),
                    Expanded(
                      flex: 6,
                      child: _MailtoComposerCard(
                        formKey: _formKey,
                        nameController: _nameController,
                        subjectController: _subjectController,
                        messageController: _messageController,
                        email: widget.profile.email,
                        onCompose: _composeEmail,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ContactInfoColumn(
                      profile: widget.profile,
                      onDownloadResume: widget.onDownloadResume,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _MailtoComposerCard(
                      formKey: _formKey,
                      nameController: _nameController,
                      subjectController: _subjectController,
                      messageController: _messageController,
                      email: widget.profile.email,
                      onCompose: _composeEmail,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ContactInfoColumn extends StatelessWidget {
  const _ContactInfoColumn({
    required this.profile,
    required this.onDownloadResume,
  });

  final ProfileData profile;
  final VoidCallback onDownloadResume;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          eyebrow: 'Contact',
          title: profile.contactHeadline,
          subtitle: profile.contactSubtitle,
          dark: true,
        ),
        const SizedBox(height: AppSpacing.xl),
        _DirectContactRow(
          icon: Icons.mail_outline_rounded,
          label: 'Email',
          value: profile.email,
          onTap: () => ExternalLinkHelper.openEmail(
            address: profile.email,
            subject: 'Hello ${profile.fullName}',
          ),
          trailing: IconButton(
            tooltip: 'Copy email address',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: profile.email));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text('Copied ${profile.email}'),
                ),
              );
            },
            icon: const Icon(
              Icons.copy_rounded,
              size: 17,
              color: AppColors.darkTextMuted,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        _DirectContactRow(
          icon: Icons.code_rounded,
          label: 'GitHub',
          value: profile.githubHandle,
          onTap: () => ExternalLinkHelper.openUrl(profile.githubUrl),
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        _DirectContactRow(
          icon: Icons.work_outline_rounded,
          label: 'LinkedIn',
          value: profile.linkedinHandle,
          onTap: () => ExternalLinkHelper.openUrl(profile.linkedinUrl),
        ),
        const SizedBox(height: AppSpacing.lg),
        PortfolioButton(
          label: 'Download Resume',
          icon: Icons.download_rounded,
          variant: PortfolioButtonVariant.darkOutline,
          onPressed: onDownloadResume,
        ),
      ],
    );
  }
}

class _DirectContactRow extends StatelessWidget {
  const _DirectContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.darkSurface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: AppColors.electricBlueLight),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: AppTypography.monoLabel(
                        dark: true,
                        color: AppColors.darkTextMuted,
                        size: 10,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      value,
                      style: AppTypography.label(dark: true).copyWith(
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null)
                trailing!
              else
                const Icon(
                  Icons.arrow_outward_rounded,
                  size: 16,
                  color: AppColors.darkTextMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MailtoComposerCard extends StatelessWidget {
  const _MailtoComposerCard({
    required this.formKey,
    required this.nameController,
    required this.subjectController,
    required this.messageController,
    required this.email,
    required this.onCompose,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController subjectController;
  final TextEditingController messageController;
  final String email;
  final VoidCallback onCompose;

  @override
  Widget build(BuildContext context) {
    InputDecoration fieldDecoration(String label, String hint) {
      return InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: AppTypography.bodySmall(dark: true),
        hintStyle: AppTypography.bodySmall(dark: true).copyWith(
          color: AppColors.darkTextMuted.withValues(alpha: 0.7),
        ),
        filled: true,
        fillColor: AppColors.darkBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
          borderSide: const BorderSide(color: AppColors.electricBlueLight),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Email Composer',
              style: AppTypography.cardTitle(dark: true, size: 20),
            ),
            const SizedBox(height: 4),
            Text(
              'Static site notice: this form prepares a draft in your default email app addressed to $email. No message is stored on a server.',
              style: AppTypography.bodySmall(dark: true).copyWith(fontSize: 12.5),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: nameController,
              style: const TextStyle(color: AppColors.darkTextPrimary),
              decoration: fieldDecoration('Your Name', 'Alex Morgan'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Please enter your name.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: subjectController,
              style: const TextStyle(color: AppColors.darkTextPrimary),
              decoration: fieldDecoration(
                'Subject (optional)',
                'Flutter Developer Opportunity',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: messageController,
              maxLines: 4,
              style: const TextStyle(color: AppColors.darkTextPrimary),
              decoration: fieldDecoration(
                'Message',
                'Tell me a little about your project or role...',
              ),
              validator: (value) => (value == null || value.trim().length < 6)
                  ? 'Please enter a brief message.'
                  : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PortfolioButton(
                  label: 'Open Email Draft',
                  icon: Icons.send_rounded,
                  onPressed: onCompose,
                ),
                Text(
                  'Or email $email directly',
                  style: AppTypography.bodySmall(dark: true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
