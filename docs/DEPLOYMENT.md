# GitHub Pages Deployment Guide

Target repository: `https://github.com/baniksayan/portfolio`  
Target live URL: `https://baniksayan.github.io/portfolio/`

## First-Time Push

```bash
cd /Users/sayanbanik/Documents/portfolio
git init
git branch -M main
git add .
git commit -m "feat: initial Flutter Web developer portfolio"
git remote add origin https://github.com/baniksayan/portfolio.git
git push -u origin main
```

## Enable GitHub Pages (One-Time Setting)

1. Open `https://github.com/baniksayan/portfolio/settings/pages`.
2. Under **Build and deployment → Source**, select **GitHub Actions**.
3. The included workflow `.github/workflows/deploy.yml` runs automatically on every push to `main`:
   - `flutter pub get`
   - `dart analyze --fatal-infos`
   - `flutter test`
   - `flutter build web --release --base-href "/portfolio/"`
   - Copies `index.html` → `404.html` and writes `.nojekyll`
   - Uploads and deploys to GitHub Pages

## Routing & Nested Route Refreshes

The app uses `GoRouter` with **hash-based routing** (e.g., `https://baniksayan.github.io/portfolio/#/projects/serviceworks`). Refreshing any nested route returns HTTP `200 OK` directly from `index.html` without console 404 errors.

## Future Updates Workflow

Whenever you add a project, screenshot, certification, skill, or updated resume:

```bash
dart analyze --fatal-infos
flutter test
git add .
git commit -m "chore: update portfolio content"
git push
```

GitHub Actions rebuilds and publishes the updated site automatically.

## Security Checklist Before Pushing

- Never commit API secrets, tokens, or `.env` files.
- Never commit proprietary company source code.
- Only commit authorized, sanitized screenshots for **ServiceWorks** and **WhizEats Pro**.
