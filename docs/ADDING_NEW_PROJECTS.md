# Adding & Maintaining Projects, Skills, and Certifications

All portfolio content is driven by JSON files under `assets/data/`. You do **not** need to edit any Flutter UI widgets to expand your portfolio.

## 1. Add a New Project

1. Create a folder for its images:
   ```text
   assets/projects/<your_project_id>/
   ```
   If the project has separate platforms (e.g. mobile & tablet), create subfolders:
   ```text
   assets/projects/<your_project_id>/mobile/
   assets/projects/<your_project_id>/tablet/
   ```
2. Register the new folder(s) under `flutter: assets:` in `pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/projects/<your_project_id>/
       - assets/projects/<your_project_id>/mobile/
       - assets/projects/<your_project_id>/tablet/
   ```
3. Append a new entry to the `"projects"` array in `assets/data/projects.json`:
   ```json
   {
     "id": "my-new-app",
     "title": "My New App",
     "subtitle": "Short one-line summary",
     "category": "Personal",
     "status": "Completed",
     "featured": true,
     "isConfidential": false,
     "projectType": "Flutter Mobile Application",
     "architecture": "MVVM · Riverpod",
     "startDate": "2027",
     "endDate": "2027",
     "accentHex": "#2563EB",
     "description": "First paragraph.\n\nSecond paragraph.",
     "roleSummary": "What you designed and implemented.",
     "highlights": ["Key engineering highlight."],
     "features": ["Feature A", "Feature B"],
     "technologies": ["Flutter", "Dart", "Riverpod"],
     "platforms": ["Android", "iOS"],
     "repositoryUrl": "https://github.com/baniksayan/my-new-app",
     "liveUrl": null,
     "cover": {
       "id": "my-new-app-cover",
       "title": "My New App Preview",
       "assetPath": "assets/projects/my-new-app/dashboard.png",
       "expectedFilename": "dashboard.png",
       "aspectRatio": 0.4615,
       "recommendedDimensions": "1080 × 2340 px",
       "deviceType": "mobile",
       "orientation": "portrait",
       "wireframeKind": "dashboard"
     },
     "galleryGroups": [
       {
         "id": "mobile",
         "label": "Mobile",
         "deviceType": "mobile",
         "description": "Portrait mobile screenshots.",
         "items": []
       }
     ]
   }
   ```
4. The new project card, category filter pill (if using a new category), and route (`/#/projects/my-new-app`) appear automatically after rebuilding.

*For confidential company projects, set `"isConfidential": true`, `"repositoryUrl": null`, and include a `"confidentialityNotice"` string.*

## 2. Change Project Status

Update the `"status"` string inside `assets/data/projects.json`:
- `"Ongoing"` (green pill)
- `"Work in Progress"` (amber pill)
- `"Completed"` (blue pill)
- `"Archived"` (neutral pill)

## 3. Feature or Unfeature a Project

Toggle `"featured": true` or `"featured": false` in `assets/data/projects.json`. The **Featured** filter pill updates automatically.

## 4. Add a New Gallery Category

Inside any project's `"galleryGroups"` array, add a new group object (for example `"id": "desktop"`, `"label": "Desktop"`, `"deviceType": "desktop"`). The device selector automatically renders a new tab.

## 5. Update Technical Skills

Edit `assets/data/skills.json`. Add or remove strings inside any category's `"skills"` array, or add a whole new category object with:
- `"id"`, `"title"`, `"description"`, `"skills"`
- `"iconKey"`: `terminal`, `layers`, `account_tree`, `sync_alt`, `storage`, `cloud`, `design_services`, `build`, `devices`, or `verified`

## 6. Add Certifications

1. Optionally drop the certificate image under `assets/certificates/<filename>.png` (already registered in `pubspec.yaml`).
2. Append an object to `assets/data/certifications.json`:
   ```json
   {
     "id": "new-cert",
     "title": "Course Name",
     "issuer": "Issuing Organization",
     "issuedDate": "January 2027",
     "credentialId": null,
     "credentialUrl": null,
     "assetPath": "assets/certificates/new_cert.png",
     "recommendedDimensions": "1600 × 1131 px"
   }
   ```
   Leave `credentialUrl` as `null` unless you have the verified public verification link.

## 7. Update Public GitHub Repositories

Edit `assets/data/github_repos.json` with verified public repository metadata (never add private or confidential company repos).
