# Asset Requirements & Upload Checklist

The portfolio is fully built with honest architectural wireframe placeholders so nothing breaks while you prepare real assets. Place each uploaded file in the **exact folder path** and **filename** listed below, then run `flutter build web` (or push to `main` to deploy via GitHub Actions).

> **Important confidentiality reminder (ServiceWorks & WhizEats Pro)**
> Before uploading screenshots from company applications, verify authorization and sanitize/blur:
> - Customer names, phone numbers, emails, and addresses
> - Employee personal information
> - Private business records, internal URLs, API keys, or credentials

---

## Batch 1 — Core Brand & Documents

| Asset | Folder Path | Exact Filename | Aspect Ratio | Recommended Dimensions | Required? |
| --- | --- | --- | --- | --- | --- |
| Resume PDF | `assets/documents/` | `sayan_banik_resume.pdf` | A4 / Letter PDF | Compressed `< 2 MB` | Recommended |
| Primary Portrait | `assets/images/profile/` | `portrait.jpg` (or `.webp`/`.png`) | `4:5` vertical | `1200 × 1500 px` min | Optional |
| Secondary Photo (About) | `assets/images/about/` | `workspace.jpg` | `16:9` horizontal | `1600 × 900 px` min | Optional |
| Social Preview (OG) | `web/` | `og-preview.png` | `1.91:1` | `1200 × 630 px` | Optional |

*Note: If you do not upload photographs, the hero displays the bespoke `SB` monogram emblem automatically.*

---

## Batch 2 — ServiceWorks / SWOpsCenter (Sanitized / Authorized Only)

**Keep Mobile and Tablet strictly separate. Do not stretch mobile captures to fill tablet slots.**

### Mobile Gallery — `assets/projects/serviceworks/mobile/` (6 recommended, `9:19.5`, `1080 × 2340 px`)
- [ ] `dashboard.png` — Mobile Dashboard
- [ ] `job_details.png` — Job Details
- [ ] `scheduling.png` — Mobile Scheduling
- [ ] `technician_workflows.png` — Technician Workflows
- [ ] `tickets.png` — Tickets & Services
- [ ] `customer_details.png` — Customer Details

### Tablet Gallery — `assets/projects/serviceworks/tablet/` (6 recommended, `4:3`, `2048 × 1536 px`)
- [ ] `dashboard.png` — Tablet Dashboard (also used as project card cover)
- [ ] `scheduler.png` — Tablet Scheduling
- [ ] `dispatch.png` — Dispatch Management
- [ ] `job_management.png` — Job Management
- [ ] `routes.png` — Route Management
- [ ] `operations.png` — Operational Workflows

---

## Batch 3 — WhizEats Pro (Sanitized / Authorized Only)

### POS Tablet Gallery — `assets/projects/whizeats_pro/` (4 recommended, `4:3`, `2048 × 1536 px`)
- [ ] `waiter_dashboard.png` — Waiter Dashboard
- [ ] `table_management.png` — Table Management & Statuses (also project cover)
- [ ] `order_management.png` — Order Management & KOT
- [ ] `billing_payments.png` — Billing & Payments

### Kitchen Display System (KDS) — `assets/projects/whizeats_pro/kds/` (2 recommended, `16:9`, `1920 × 1080 px`)
- [ ] `active_orders.png` — KDS Active Orders Board
- [ ] `ticket_status.png` — KDS Ticket Status Flow

---

## Batch 4 — Personal & Business Projects

### Paper Pen Publishing House — `assets/projects/paper_pen/`
Desktop Web (`16:10`, `1920 × 1200 px`):
- [ ] `desktop_home.png` — Homepage & Brand Identity (also project cover)
- [ ] `desktop_books.png` — Book Showcases
- [ ] `desktop_fairs.png` — Book Fair Promotional Section

Mobile Web (`9:19.5`, `1080 × 2340 px`):
- [ ] `mobile_home.png` — Mobile Homepage
- [ ] `mobile_books.png` — Mobile Book Showcase

### ISBN Book Price Scanner / BookFair Manager — `assets/projects/isbn_scanner/` (`9:19.5`, `1080 × 2340 px`)
- [ ] `login.png` — Splash & Login
- [ ] `dashboard.png` — Main Dashboard (also project cover)
- [ ] `barcode_scanner.png` — ISBN Barcode Scanner
- [ ] `search_results.png` — Manual Search & Results
- [ ] `book_details.png` — Book Details & Inventory

### Mandal Variety — `assets/projects/mandal_variety/`
Mobile (`9:19.5`, `1080 × 2340 px`):
- [ ] `home.png` — Homepage & Discovery (also project cover)
- [ ] `product_details.png` — Product Listings & Details
- [ ] `cart_checkout.png` — Cart & Checkout
- [ ] `order_tracking.png` — Order Tracking & Auth

Optional Before & After Redesign (`16:10`, `1600 × 1000 px` each):
- [ ] `redesign_before.png`
- [ ] `redesign_after.png`

### Dating Application — `assets/projects/dating_app/` (`9:19.5`, `1080 × 2340 px`)
- [ ] `auth_otp.png` — Authentication & OTP
- [ ] `onboarding.png` — Guided Onboarding (also project cover)
- [ ] `photo_upload.png` — Photo Uploads

### SmartSplit — `assets/projects/smartsplit/`
Mobile (`9:19.5`, `1080 × 2340 px`):
- [ ] `onboarding.png` — Splash & Onboarding
- [ ] `dashboard.png` — Dashboard & Expense Split (also project cover)
- [ ] `bill_split.png` — Restaurant Bill Splitting

Optional Desktop Showcase (`16:10`, `1920 × 1200 px`):
- [ ] `desktop_dashboard.png` — Desktop / Multi-Platform Canvas

---

## Batch 5 — Certificates (Optional)

Folder: `assets/certificates/` (`1.414:1` / A4 landscape, recommended `1600 × 1131 px`):
- [ ] `simplilearn_flutter.png` — Introduction to Flutter Course (Simplilearn SkillUp)
- [ ] `ibm_html.png` — Create a Simple Web Page with HTML in 10 Minutes (IBM)
- [ ] `linkedin_generative_ai.png` — What Is Generative AI? (LinkedIn)
- [ ] `microsoft_365.png` — What Is Microsoft 365? (Microsoft 365)

---

## File Format & Optimization Tips

- Prefer **WebP** or optimized **PNG** (`< 400 KB` per mobile screenshot, `< 700 KB` per tablet/web screenshot) for fast GitHub Pages load times while keeping originals backed up elsewhere.
- If you change a file extension (for example `.png` → `.webp`), update the matching `assetPath` inside `assets/data/projects.json`, `assets/data/ui_showcase.json`, or `assets/data/certifications.json`.
- Whenever you add a **new subfolder**, also list that folder path under `flutter: assets:` in `pubspec.yaml`.
