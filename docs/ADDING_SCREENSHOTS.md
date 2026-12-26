# Adding, Replacing & Removing Screenshots

Flutter bundles assets listed in `pubspec.yaml` at build time. The app reads Flutter's generated `AssetManifest` at runtime so missing images automatically render a polished placeholder instead of throwing console errors.

## Add a Screenshot

1. Copy your optimized image (`.png` or `.webp`) into the matching folder (see [ASSET_REQUIREMENTS.md](../ASSET_REQUIREMENTS.md)), for example:
   ```text
   assets/projects/serviceworks/mobile/dashboard.png
   ```
2. Verify that the folder is declared under `flutter: assets:` in `pubspec.yaml`. (All current project folders are already registered.)
3. If it matches an existing slot in `assets/data/projects.json` or `assets/data/ui_showcase.json`, no JSON edit is needed.
4. To add a brand-new screenshot slot, append an entry to the relevant `items` array inside `galleryGroups`:
   ```json
   {
     "id": "sw-m-new-screen",
     "title": "Screen Title",
     "assetPath": "assets/projects/serviceworks/mobile/new_screen.png",
     "expectedFilename": "new_screen.png",
     "aspectRatio": 0.4615,
     "recommendedDimensions": "1080 × 2340 px",
     "deviceType": "mobile",
     "orientation": "portrait",
     "wireframeKind": "dashboard",
     "description": "Concise description of what this screen demonstrates."
   }
   ```
   Recommended `aspectRatio` values:
   - Mobile portrait (`1080 × 2340`): `0.4615`
   - Tablet landscape (`2048 × 1536`): `1.333`
   - Desktop / Web (`1920 × 1200`): `1.6`
   - KDS / Widescreen (`1920 × 1080`): `1.778`

## Replace a Screenshot

Overwrite the file with the **same filename** in the same folder (or upload a new filename and update `assetPath` + `expectedFilename` in JSON). Rebuild and deploy.

## Remove an Old Screenshot

1. Delete the image file from `assets/projects/...`.
2. Remove its item object from `assets/data/projects.json` (and `assets/data/ui_showcase.json` if referenced there). If you leave the JSON entry intact, the UI safely falls back to its placeholder card.

## Add a New Gallery Category

Add a new object inside `galleryGroups` in `assets/data/projects.json` (for example `web`, `desktop`, `tablet`, `kds`, or `figma`). The `GalleryDeviceSelector` and lightbox adapt automatically.
