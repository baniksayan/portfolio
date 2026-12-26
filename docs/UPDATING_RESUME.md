# Updating Resume & Profile Photographs

## Replace Your Resume PDF

1. Export your latest resume as a PDF (recommended `< 2 MB`).
2. Save it at:
   ```text
   assets/documents/sayan_banik_resume.pdf
   ```
3. To change the downloaded filename shown to recruiters (default `Sayan_Banik_Resume.pdf`), update `"resumeDownloadFilename"` in `assets/data/profile.json`.
4. Commit, push, and deploy (see [DEPLOYMENT.md](DEPLOYMENT.md)).

When `sayan_banik_resume.pdf` exists in the Flutter bundle, every **Download Resume** button triggers an instant Blob-based browser download — guaranteed to work under any GitHub Pages base-href. If the file is missing, the button honestly informs visitors and offers a pre-filled email request link.

## Update Profile Photographs

All photographs are **optional**.

- **Primary Hero Portrait (`4:5`, min `1200 × 1500 px`)**
  Save as `assets/images/profile/portrait.jpg` (`.webp` and `.png` fallbacks are checked automatically too).
- **Secondary About Photo (`16:9`, min `1600 × 900 px`)**
  Save as `assets/images/about/workspace.jpg`.
- **Social Sharing Preview (`1200 × 630 px`)**
  Optionally place at `web/og-preview.png` and update the `og:image` and `twitter:image` meta tags in `web/index.html`.

If you use a different filename, update `"portraitAssetPath"` or `"aboutImageAssetPath"` in `assets/data/profile.json`.
