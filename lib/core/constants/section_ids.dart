/// Canonical section identifiers used by navigation, scroll-spy, and routing.
enum PortfolioSectionId {
  home('home', 'Home'),
  about('about', 'About'),
  experience('experience', 'Experience'),
  projects('projects', 'Projects'),
  uiShowcase('ui-showcase', 'UI/UX Showcase'),
  skills('skills', 'Skills'),
  certifications('certifications', 'Certifications'),
  github('github', 'GitHub'),
  contact('contact', 'Contact');

  const PortfolioSectionId(this.slug, this.label);

  final String slug;
  final String label;

  static PortfolioSectionId? fromSlug(String? slug) {
    if (slug == null) return null;
    for (final section in values) {
      if (section.slug == slug) return section;
    }
    return null;
  }
}
