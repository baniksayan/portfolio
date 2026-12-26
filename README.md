# Sayan Banik — Developer Portfolio

A production-ready, responsive **Flutter Web** personal portfolio showcasing professional Flutter development, UI/UX engineering across mobile, tablet, desktop, and web platforms, enterprise field-service experience, personal projects, certifications, and verified public GitHub repositories.

## Architecture

Feature-first, JSON-driven Flutter Web architecture designed to grow indefinitely without modifying UI components when adding new projects, screenshots, skills, experience entries, or certifications.

```text
portfolio/
├── .github/workflows/deploy.yml   # Automated GitHub Pages CI/CD
├── assets/
│   ├── animations/
│   ├── certificates/              # Optional certificate scans/PDFs
│   ├── data/                      # Single source of truth (JSON)
│   │   ├── profile.json
│   │   ├── experience.json
│   │   ├── projects.json
│   │   ├── skills.json
│   │   ├── certifications.json
│   │   ├── github_repos.json
│   │   └── ui_showcase.json
│   ├── documents/                 # Resume PDF slot
│   ├── fonts/                     # Locally bundled Plus Jakarta Sans, Inter, JetBrains Mono
│   ├── icons/
│   ├── images/
│   │   ├── profile/               # Optional hero portrait
│   │   └── about/                 # Optional secondary 16:9 photo
│   └── projects/                  # Per-project screenshot folders (mobile/tablet separated)
├── docs/
│   ├── ADDING_NEW_PROJECTS.md
│   ├── ADDING_SCREENSHOTS.md
│   ├── UPDATING_RESUME.md
│   └── DEPLOYMENT.md
├── lib/
│   ├── core/                      # Constants, theme, routing, utils, reusable widgets
│   ├── data/                      # Typed models, JSON data source, AssetManifest checker, repository
│   ├── features/                  # home, about, experience, projects, project_details,
│   │                              # ui_showcase, skills, certifications, github, contact
│   ├── shared/widgets/            # Buttons, tag pills, footer, lightbox, resume helper
│   └── main.dart
├── test/                          # Model, calculator, and responsive widget tests
├── web/                           # SEO meta tags, Open Graph, manifest, robots.txt, sitemap.xml
├── ASSET_REQUIREMENTS.md          # Full screenshot & asset upload checklist
└── pubspec.yaml
```

## Key Features

- **Hybrid Premium Design System**: Deep obsidian hero and closing contact band paired with crisp pure-white and soft neutral editorial content sections, restrained electric-blue/indigo accents, and locally bundled typography (`Plus Jakarta Sans`, `Inter`, `JetBrains Mono`).
- **Dynamic Experience Duration**: Automatically calculates experience length from `experienceStartDate` (`2025-06-01`) in `assets/data/profile.json`.
- **Theme-Aware Sticky Navigation & Scroll-Spy**: Crisp semi-opaque obsidian surface over the dark hero and closing Contact band, transitioning smoothly to clean white over content sections — wrapped in `RepaintBoundary` and driven by targeted `ValueNotifier`s (zero full-page scroll rebuilds, zero GPU `BackdropFilter` stalls).
- **Strictly Separated Platform Galleries**: Project detail pages render dynamic device tabs (`[Mobile]` and `[Tablet]` for ServiceWorks, `[POS Tablet]` and `[Kitchen Display (KDS)]` for WhizEats Pro, `[Desktop Web]` and `[Mobile Web]` for Paper Pen Publishing House). Screenshots never stretch across incompatible aspect ratios.
- **Interactive UI/UX Showcase**: Filterable across all 7 categories (`Mobile Application UI`, `Tablet Application UI`, `Desktop Application UI`, `Web Design`, `Responsive Design`, `Before & After Redesign`, `Figma to Flutter Implementation`) with an interactive drag-to-compare slider and zoomable keyboard-navigable lightbox (`Esc`, `←`, `→`).
- **Zero Broken Assets / Zero 404 Console Errors**: Uses Flutter's `AssetManifest` to detect which real images and resume PDFs are bundled. Unuploaded slots display honest architectural wireframe placeholders with exact filename, aspect ratio, and recommended dimensions.
- **Confidentiality First**: ServiceWorks and WhizEats Pro display clear `Professional Experience / Confidential Product` labels and never expose source-code links.
- **Honest Static Contact & Resume Handling**: Mailto-based email composer (no fake backend submission) and genuine Blob PDF download once `assets/documents/sayan_banik_resume.pdf` is provided.
- **GitHub Pages Ready**: Hash-based `GoRouter` routing (`/#/projects/<id>`) prevents 404 errors on nested-route refresh under `/portfolio/`.

## Local Development

```bash
flutter pub get
flutter run -d chrome
```

## Verification

```bash
dart analyze --fatal-infos
flutter test
flutter build web --release --base-href "/portfolio/"
```

## Maintenance Guides

- [Asset Upload Checklist](ASSET_REQUIREMENTS.md)
- [Adding & Updating Projects](docs/ADDING_NEW_PROJECTS.md)
- [Adding, Replacing & Removing Screenshots](docs/ADDING_SCREENSHOTS.md)
- [Updating Resume & Profile Photos](docs/UPDATING_RESUME.md)
- [GitHub Pages Deployment](docs/DEPLOYMENT.md)
