# Assets Inventory

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`. Paths are relative to that repository. File sizes were read
> with `stat`; PNG dimensions and colour types were read from the PNG `IHDR` chunk.
>
> Legend — **[V]** verified in source · **[I]** inferred · **[R]** recommendation · **[?]** unresolved.

## 1. Summary

The web repository tracks **three** binary assets, and one of them is an empty file **[V]**
(`git ls-files` filtered for png / jpg / gif / svg / ico / webp / woff / ttf / otf / mp4 / pdf).
`public/` contains only `brand/`, `favicon.ico`, `index.php` and `robots.txt`; `resources/` contains
only `css/`, `erp/catalog.json`, `js/` and `views/` — no images and no fonts.

| What the mobile app needs | Available in the web repo? |
|---|---|
| Horizontal logo (raster) | Yes — 485 × 129 PNG with a baked-in white plate |
| Square mark (raster) | Yes — 128 × 128 PNG |
| Vector logo / mark | **No** |
| Logo for dark backgrounds | **No** |
| App icon (1024 × 1024), Android adaptive icon layers | **No** |
| Splash asset | **No** |
| Notification small icon | **No** |
| Font files | **No** — fonts come from npm packages at build time |
| Icon set | Not as files — `lucide-react` npm package |
| Illustrations, Lottie, video | None exist — decorative art is CSS or WebGL |

## 2. Asset table

| Path | Format | Pixels | Size | Purpose | Where used | Reusable in Flutter? |
|---|---|---|---|---|---|---|
| `public/brand/findo-logo.png` | PNG, 8-bit palette (colour type 3) + transparency | **485 × 129** | 10,839 bytes | Full horizontal logo (wordmark). 60% of pixels are opaque white and 19.6% transparent (transparent outer corners only; opaque area x 5–481, y 9–118) — the logo sits on **its own white plate** | Sign-in brand panel at 48px high inside a white pill with a rim (`resources/js/features/auth/auth-layout.tsx:39`); sign-in top bar at 36px (`:63`); printed record header at 40px (`resources/js/components/records/record-sheet.tsx:261`); e-mail header at 180 × 48 (`resources/views/vendor/mail/html/header.blade.php:6`); returned by the API (`app/Http/Controllers/Api/AppController.php:36`) | **Yes, with limits.** Bundle as-is for the sign-in screen and about/print headers. 129px tall is enough for up to 43 logical px at 3× density (64 at 2×); the web's 48px size would be slightly soft on 3× phones. It cannot be placed directly on a dark or coloured background because of the white plate — keep it on a white pill as the web does |
| `public/brand/findo-mark.png` | PNG, 8-bit RGBA (colour type 6) | **128 × 128** | 11,551 bytes | Square brand mark. 35.7% transparent; opaque area x 6–121, y 7–121; the centre is opaque white | The page's real favicon (`resources/views/app.blade.php:10`, `type="image/png"`); sidebar brand at 46px inside a 52px white disc (`resources/js/components/layout/sidebar.tsx:18`); returned by the API (`AppController.php:37`) | **Yes for in-app use, no for the launcher.** Fine inside the app up to ~42 logical px at 3× (the web's 46px is marginal). **Not usable as an app icon** — 128px against the 1024px stores require; upscaling would be visibly blurred |
| `public/favicon.ico` | — | — | **0 bytes** (empty file) | Placeholder only. Browsers requesting `/favicon.ico` directly get an empty response; the declared icon is the PNG mark | Not referenced in code | **No.** Nothing to reuse |

Colours measured from the PNG pixels **[V]** (decoded by the previous analyst): logo — white
`#FFFFFF`, near-black `#010005`, navy ≈ `#0F3C5B` / `#103B5A` / `#0D3C5F`, terracotta `#BF553D`,
coral ≈ `#F9785B` / `#F47758` / `#F37C58`; mark — white, navy `#0F3C5B`, terracotta `#BF553D`. These
are close to, but **not identical with**, the UI tokens (`--navy` `#123B53`, `--ember-strong`
`#A84731`, `--ember` `#ED795F` — see `DESIGN_SYSTEM.md` §2). Which set is the official brand palette
is unresolved (§9).

### 2.1 How the web presents the logo **[V]**

The UI never shows the logo on the page background. It is always on white: a white pill with a
`--rim` border on the sign-in screen (`auth-layout.tsx:39,63`) and a 52px white disc in the sidebar
(`sidebar.tsx:17`) — **including in dark mode**. Next to the mark the sidebar renders the name as
live text, not as an image: "FindoGroup **ERP**" (ERP in terracotta) and "ENTERPRISE WORKSPACE",
always `dir="ltr"` (`sidebar.tsx:14-30`).

**[R]** Until dark-background variants exist, Flutter should do the same: logo and mark on a white
pill / disc in both themes.

## 3. Fonts

Fonts are **not in the repository**. They are npm dependencies bundled by Vite at build time **[V]**:

| Package | Version (`package.json:14-15` → lock) | Weights imported (`resources/js/main.tsx:1-7`) | Weights actually used |
|---|---|---|---|
| `@fontsource/ibm-plex-sans-arabic` | `^5.2.6` → 5.3.0 | 300, 400, 500, 600, 700 | 400, 500, 600, 700 (`font-light` is never used) |
| `@fontsource/ibm-plex-mono` | `^5.2.6` → 5.3.0 | 400, 500 | 400 only, in one place (`resources/js/features/admin/exchange-page.tsx:925`) |

- No `<link>` to Google Fonts, no `@font-face`, no `.woff*` / `.ttf` / `.otf` files anywhere in the
  repo **[V]**. The web font files exist only inside `node_modules` (not installed in the inspected
  clone) and in the built bundle **[I]**.
- Live check on 2026-12-01: the sign-in page loaded weights 400 / 500 / 600 / 700 of IBM Plex Sans
  Arabic, which agrees with the "used" column.
- One family serves both scripts: IBM Plex Sans Arabic includes Latin glyphs **[I]**, and the web
  uses no other UI font (`resources/css/app.css:150`).

### 3.1 Files the app needs **[R]**

The font files must be obtained from the **official IBM Plex release** (the `IBM/plex` project) —
not extracted from the web bundle, which contains subsetted web fonts. Flutter needs static TTF/OTF
files. The file names below follow the IBM Plex naming convention and must be confirmed against the
release **[I]**.

| File | Family | Weight | Needed? |
|---|---|---|---|
| `IBMPlexSansArabic-Regular.ttf` | IBM Plex Sans Arabic | 400 | Yes — body |
| `IBMPlexSansArabic-Medium.ttf` | IBM Plex Sans Arabic | 500 | Yes |
| `IBMPlexSansArabic-SemiBold.ttf` | IBM Plex Sans Arabic | 600 | Yes — dominant emphasis weight |
| `IBMPlexSansArabic-Bold.ttf` | IBM Plex Sans Arabic | 700 | Yes — headings, figures |
| `IBMPlexSansArabic-Light.ttf` | IBM Plex Sans Arabic | 300 | No — imported on the web but unused |
| `IBMPlexMono-Regular.ttf` | IBM Plex Mono | 400 | Only if the one admin screen that uses it is ported |
| `IBMPlexMono-Medium.ttf` | IBM Plex Mono | 500 | No — imported on the web but unused |
| Licence text (OFL) | — | — | Yes — ship alongside the fonts and register it on the app's licences page |

**Licence:** IBM Plex is published under the SIL Open Font License 1.1 **[I]** — not verified from the
package in this phase. Confirm from the licence file in the official release before bundling (§9).

**[R]** Bundle the fonts in the app instead of downloading them at run time: the first screen
(sign-in) is Arabic text, and a network font would flash a fallback face or fail offline.

The web also uses `system-ui` for a few Latin micro-labels (brand wordmark, record codes, count
badge — `sidebar.tsx:22,25`; `app.css:297`; `resources/js/components/ui/feedback.tsx:41`). That needs
no asset: it is the platform font.

## 4. Icons

| Item | Value | Source |
|---|---|---|
| Library | `lucide-react` `^0.515.0` (lock 0.515.0) | `package.json:30`; `components.json:13` **[V]** |
| Delivery | React components from the npm package — **no icon files in the repo** | **[V]** |
| Stroke | Default 2 redrawn at 1.65 by CSS | `app.css:275-278` **[V]** |
| Keys sent by the backend | 19 keys (13 modules + 6 KPI) mapped to Lucide components, fallback `FileText` | `resources/js/lib/icons.ts:25-47` **[V]** — full map in `DESIGN_SYSTEM.md` §11.2 |

**[R]** Use a Flutter package that ships the Lucide set (`lucide_icons_flutter` is the candidate to
verify in Phase 1 — no version is claimed here) rather than copying SVG files into the project. If
the 1.65 stroke turns out to be mandatory and the package cannot render it, the fallback is to bundle
the specific Lucide SVGs used (Lucide is ISC-licensed **[I]**) under `assets/icons/` and render them
with an SVG package.

## 5. Inline SVG, CSS art and remote resources **[V]**

| Item | What it is | Reusable? |
|---|---|---|
| HR points ring | The only inline `<svg>` in the app: two `<circle>`s — `resources/js/features/hr/discipline.tsx:229-240` | Redraw with a `CustomPainter` arc; nothing to export |
| Inline SVG logo | **None.** No SVG logo in TSX, Blade or `public/` | — |
| Brand orb, empty-state orb, dashboard hero (cube, orbits, orbs, grid), assistant dots | Pure CSS gradients and shapes — `app.css:378-518` | No files. Rebuild as Flutter decorations / painters from the values in `DESIGN_SYSTEM.md` §2.9 and §12.1, or drop the purely decorative ones |
| Sign-in "threads" background | Raw WebGL2 shader component vendored from reactbits.dev — `resources/js/components/reactbits/Threads.tsx` (587 lines); line colours `#ED795F` / `#F4A787` (`auth-layout.tsx:25-26`) | Not portable. Replace with a static gradient or a light `CustomPainter` (`DESIGN_SYSTEM.md` §9.2) |
| Map tiles | Remote: `https://tile.openstreetmap.org/{z}/{x}/{y}.png` — `resources/js/features/marketing/audience-map.tsx:54` | Remote service, not an asset. Subject to the tile provider's usage policy if the map screen is ported |
| Illustrations, Lottie, video, audio | None exist | — |
| Web manifest, `apple-touch-icon`, Open Graph image | Not present in `app.blade.php` or `public/` | — |

## 6. Logo served by the API **[V]**

`GET /api/v1/app/config` is public (throttled 60/min — `routes/api.php:30,42`) and returns, among
other start-up values, the two brand image URLs — `app/Http/Controllers/Api/AppController.php:27-54`:

| Field | Value on the live deployment |
|---|---|
| `logo` | `https://erpnew.findosystem.com/brand/findo-logo.png` |
| `mark` | `https://erpnew.findosystem.com/brand/findo-mark.png` |

The values are built with Laravel's `url()` helper, so they follow the deployment's base URL **[I]**.
The same response carries `name`, `company`, `locales` (`['ar','en']`), `default_locale` (`'ar'`),
`currency`, `timezone`, `server_time`, `api_base`, `push_enabled`, `attachment_max_kb` and an `app`
block with version / store-URL fields. It returns **no colours and no theme data** — the app must
carry the palette itself.

**[R]** The app can load these images at run time, which lets the company change its logo without an
app release. Recommended use:

- **Bundle** `findo-logo.png` and `findo-mark.png` as the default, so the sign-in screen renders
  instantly and offline.
- **Optionally override** with the URLs from `/app/config`, cached on disk, when they differ.
- Do **not** rely on the API for the launcher icon, splash or notification icon — those are compiled
  into the app binary and cannot be remote.
- The API images are the same low-resolution PNGs as in the repo, so run-time loading does not solve
  the resolution problem in §7.

## 7. Missing for a mobile app — to request from the brand owner

None of the following exists in the web repository. Pixel sizes in this table are platform
requirements as generally documented **[I]**; confirm against the current Apple and Google
guidelines in Phase 1 before producing final artwork.

| # | Asset | Why it is needed | Specification to request |
|---|---|---|---|
| 1 | **Vector logo** (SVG, plus the source AI / PDF / Figma file) — full horizontal logo | The only logo is a 485 × 129 PNG; it is soft at 3× density at the sizes the web uses | Transparent background, no baked-in white plate |
| 2 | **Vector mark** (SVG) — the square symbol alone | Source for the app icon, splash and in-app brand disc; the PNG is 128 × 128 | Transparent background |
| 3 | **White / monochrome logo and mark** for dark backgrounds | The app has a dark theme (`#152832` background). The current logo can only sit on white | One-colour white version and, if the brand allows, a light-on-dark full-colour version |
| 4 | **App icon master, 1024 × 1024** | App Store and launcher icons on both platforms | Square, no transparency, no rounded corners (the platforms apply the mask), artwork kept inside a central safe zone |
| 5 | **Android adaptive icon** — separate **foreground** and **background** layers | Android masks icons to circles, squircles, etc. | Two 108 × 108 dp layers (432 × 432 px at xxxhdpi); foreground artwork inside the central 66 dp (264 px) safe zone; background as a flat colour or image. Optionally a monochrome layer for themed icons |
| 6 | **Splash asset** | Native launch screen before Flutter draws | Centred mark on a flat brand colour, for light and dark. On Android 12+ the splash icon is masked to a circle, so the mark needs the same kind of safe zone as the adaptive icon. The background colours can come from the web tokens (`--paper` `#E6E5E4` / `#152832`) unless the brand owner specifies otherwise |
| 7 | **Notification small icon** (Android) | The status-bar icon must be a flat silhouette; a full-colour logo renders as a white square | **White silhouette on a transparent background**, simple shape, 24 × 24 dp (96 × 96 px at xxxhdpi), plus the accent colour to tint it — `--ember-strong` `#A84731` is the natural candidate **[R]** |
| 8 | **A real `favicon.ico`** | `public/favicon.ico` is 0 bytes. Not needed by the mobile app, but worth reporting to the web team; it also matters if the Flutter web target is ever shipped | Multi-size ICO generated from the mark |
| 9 | **Brand guidelines** | Official colour values, clear space, minimum sizes, permitted backgrounds | See §9 |
| 10 | **Store listing artwork** (feature graphic, screenshots) | Needed at release time, not for development | Out of scope for Phase 0; listed so it is not forgotten |

**[R]** Do not generate the launcher icon by upscaling `findo-mark.png`. If the vector source cannot
be obtained in time, development builds can use the 128px mark as a clearly temporary placeholder.

## 8. Recommended Flutter asset layout **[R]**

A proposal only — no files were created in the Flutter project in this phase. The project currently
has no `assets/` folder.

```text
assets/
  brand/
    findo-logo.png            # copy of public/brand/findo-logo.png (485×129) — replace with hi-res when supplied
    findo-mark.png            # copy of public/brand/findo-mark.png (128×128) — replace with hi-res when supplied
    findo-logo.svg            # requested (§7 #1)
    findo-logo-white.svg      # requested (§7 #3)
    findo-mark.svg            # requested (§7 #2)
    findo-mark-white.svg      # requested (§7 #3)
  fonts/
    IBMPlexSansArabic-Regular.ttf
    IBMPlexSansArabic-Medium.ttf
    IBMPlexSansArabic-SemiBold.ttf
    IBMPlexSansArabic-Bold.ttf
    IBMPlexMono-Regular.ttf   # only if the monospace screen is ported
    OFL.txt                   # font licence, shown on the licences page
  icons/                      # only if Lucide SVGs are bundled instead of using a package (§4)
  launcher/                   # source artwork for icon / splash generators — not shipped at run time
    icon-1024.png             # requested (§7 #4)
    adaptive-foreground.png   # requested (§7 #5)
    adaptive-background.png   # requested (§7 #5)
    splash-mark.png           # requested (§7 #6)
    notification-small.png    # requested (§7 #7)
```

Notes:

- Declare the two font families in `pubspec.yaml` with explicit `weight:` entries (400 / 500 / 600 /
  700) so Flutter never synthesises a bold.
- If PNG brand images are kept, add `2.0x/` and `3.0x/` resolution variants once higher-resolution
  sources exist; with the current files there is only one resolution to ship.
- Platform outputs (Android `mipmap-*`, iOS `AppIcon.appiconset`, launch screens) should be generated
  from `assets/launcher/` by tooling chosen in Phase 1, not maintained by hand.
- Keep everything that came from the web repo byte-identical to the source and note the source
  commit, so a later logo update is a file swap.

## 9. Unresolved questions

| # | Question | Why it matters |
|---|---|---|
| 1 | **[?]** Is there a brand guidelines document? | Not found in source. The UI tokens (`#123B53` / `#A84731` / `#ED795F`), the logo's own pixels (`#0F3C5B` / `#BF553D` / `#F9785B`) and the map constants (`#1f4e6b` / `#c8553d`) are three slightly different palettes — which one is official for the app icon and splash? |
| 2 | **[?]** Who owns the logo source files, and can vector versions and dark-background variants be supplied (§7 #1–3)? | Blocks the launcher icon, splash and any logo use on the dark theme. |
| 3 | **[?]** Is there licence clearance to bundle the IBM Plex fonts in a distributed mobile app? | Expected to be SIL OFL 1.1 **[I]**, which permits bundling, but it was not verified from the package or the official release in this phase. |
| 4 | **[?]** Should the app load `logo` / `mark` from `GET /api/v1/app/config` at run time, or always use the bundled files? | Decides whether a logo change needs an app release (§6). |
| 5 | **[?]** What background colour should the launcher icon and splash use — white (as the web always shows the logo), `--paper`, or a brand colour? | Not derivable from source: the web has no app icon, manifest or splash. |
| 6 | **[?]** Does the app need to be white-labelled per company (the config returns `company` and logo URLs)? | If yes, launcher icon and name become per-build flavours; if no, one set of assets is enough. |
| 7 | **[?]** Which Lucide package for Flutter, and is the 1.65 stroke mandatory (§4)? | Decides package vs bundled SVG icons. |
| 8 | **[?]** Exact file names and available static weights in the current official IBM Plex release (§3.1). | The names listed follow the convention but were not checked against the release. |
