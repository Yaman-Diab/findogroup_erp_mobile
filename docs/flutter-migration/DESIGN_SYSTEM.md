# Design System

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`. Paths are relative to that repository. Every colour in the
> web source is written as hex; alpha values below are `AA / 255` and Flutter values are
> `Color(0xAARRGGBB)`. `rem` values are converted at the browser default of 16px (the app never
> sets a root font size — `resources/css/app.css:215-219`).
>
> Legend — **[V]** verified in source · **[I]** inferred · **[R]** recommendation · **[?]** unresolved.

This document describes the visual identity of the existing web ERP so that the Flutter app can
reproduce it. It does not redesign anything. Where the web has no value for something, the text
says "not found in source" instead of proposing one.

---

## 1. Identity summary

- **Frosted glass over a warm-to-cool gradient.** The page is a fixed multi-radial gradient
  (peach bottom-left, blue-grey bottom-right, warm sand upper-left in light; rust and teal on a deep
  teal ground in dark). Almost every surface on top of it is translucent white with a white "rim"
  border and a backdrop blur — `resources/css/app.css:9-14, 20-24, 305-334` **[V]**.
- **Terracotta means "active".** One accent family: coral `#ED795F` for marks, dots and chart lines;
  terracotta `#A84731` for active text, links, checked controls and the primary button gradient —
  `app.css:57-63` **[V]**.
- **Deep teal is the second brand colour** (`--navy` `#123B53`): headings, tooltips, chart series. It
  flips to a pale tint in dark mode — `app.css:51-55, 117-120` **[V]**.
- **Pills and large radii.** Buttons, inputs, selects, chips and topbar controls are fully rounded;
  cards use 17–32px radii — `app.css:190-195` **[V]**.
- **One typeface for both scripts:** IBM Plex Sans Arabic for Arabic and English, 14px body,
  semibold (600) as the dominant emphasis weight — `app.css:150`, `resources/js/main.tsx:1-7` **[V]**.
- **Thin-stroke line icons** (Lucide redrawn at stroke 1.65) — `app.css:275-278` **[V]**.
- **No per-module colour coding.** The 13 modules differ only by icon — `resources/js/lib/icons.ts:25-45` **[V]**.
- **Arabic-first and RTL by default**, with Latin digits everywhere — `resources/views/app.blade.php:2`,
  `resources/js/lib/i18n.ts:22-24` **[V]**.

---

## 2. Colour system

### 2.0 How tokens are defined **[V]**

Tokens are CSS custom properties on `:root` (light, `app.css:15-86`) overridden on
`[data-theme='dark']` (`app.css:88-147`) and mapped to Tailwind utilities by `@theme inline`
(`app.css:149-212`). There is no `oklch()`, `hsl()` or `rgb()` anywhere in the CSS or TSX. The
project does **not** use the stock shadcn token names (`--background`, `--primary`, `--card`, …);
it uses its own: `paper / sheet / surface / ink / muted / rim / line / ember / harbor / navy / ok /
warn / bad / violet`.

### 2.1 Brand, accent and secondary **[V]**

| Token | Light hex | α | Light Flutter | Dark hex | α | Dark Flutter | Role | Line (L / D) |
|---|---|---|---|---|---|---|---|---|
| `--ember` | #ED795F | 1 | `0xFFED795F` | #F08A70 | 1 | `0xFFF08A70` | Coral accent: marks, dots, chart line, active module icon | 58 / 122 |
| `--ember-strong` | #A84731 | 1 | `0xFFA84731` | #FFB19B | 1 | `0xFFFFB19B` | Terracotta: active text, links-as-buttons, badge fill, checked controls | 59 / 123 |
| `--ember-soft` | #ED795F | 0.122 | `0x1FED795F` | #F08A70 | 0.141 | `0x24F08A70` | Soft accent fill; text selection background | 60 / 124 |
| `--on-accent` | #FFFFFF | 1 | `0xFFFFFFFF` | #152C39 | 1 | `0xFF152C39` | Text/icon on `ember-strong` | 61 / 125 |
| `--harbor` | #A84731 | 1 | `0xFFA84731` | #FFB19B | 1 | `0xFFFFB19B` | Link colour and the "info" tone. **Identical to `--ember-strong` in both themes** | 62 / 126 |
| `--harbor-soft` | #A84731 | 0.102 | `0x1AA84731` | #FFB19B | 0.122 | `0x1FFFB19B` | Soft link/info fill | 63 / 127 |
| `--navy` | #123B53 | 1 | `0xFF123B53` | #E5F0F4 | 1 | `0xFFE5F0F4` | Deep teal ground (tooltip, ads hero, calendar active tab). Flips light in dark mode | 52 / 117 |
| `--navy-2` | #1A4A66 | 1 | `0xFF1A4A66` | #CFE0E6 | 1 | `0xFFCFE0E6` | Chart series, gradient end | 53 / 118 |
| `--navy-ink` | #EEF4F6 | 1 | `0xFFEEF4F6` | #152C39 | 1 | `0xFF152C39` | Text on navy | 54 / 119 |
| `--navy-muted` | #BDCBD1 | 1 | `0xFFBDCBD1` | #4B5F68 | 1 | `0xFF4B5F68` | Muted text on navy | 55 / 120 |

There is no token called "primary" or "secondary". **[I]** In practice primary = the terracotta
family (`--ember-strong` plus the button gradient in §2.2) and secondary = the deep teal `--navy`.

### 2.2 Primary button colours — literals, not tokens **[V]**

These are hard-coded in `.btn-primary` (`app.css:341-356`) and must be carried as their own
constants in Flutter.

| Part | Light | Light Flutter | Dark | Dark Flutter | Line |
|---|---|---|---|---|---|
| Label / icon | #FFFFFF | `0xFFFFFFFF` | #152C39 | `0xFF152C39` | 342 / 351 |
| Gradient start (145°) | #B65B43 | `0xFFB65B43` | #FFC0A9 | `0xFFFFC0A9` | 343 / 352 |
| Gradient end | #913C29 | `0xFF913C29` | #EF9274 | `0xFFEF9274` | 343 / 352 |
| Border (1px) | #CA8067 | `0xFFCA8067` | #CA8067 (not overridden) | `0xFFCA8067` | 344 |
| Hover — flat, gradient removed | #963E2A | `0xFF963E2A` | #F6A58A | `0xFFF6A58A` | 348 / 355 |
| Shadow | `inset 0 1px #ffffff50` (white 31.4%, `0x50FFFFFF`) + `0 5px 14px #99412a13` (#99412A 7.5%, `0x1399412A`) | | same (not overridden) | | 345 |

Other button literals: secondary inset highlight `inset 0 1px #fff4` (white 26.7%, `0x44FFFFFF`,
`app.css:362`); danger border `#bd59442e` (#BD5944 18%, `0x2EBD5944`, `app.css:371`); disabled
opacity `0.42` (`resources/js/components/ui/button.tsx:12`).

### 2.3 Backgrounds and surfaces **[V]**

| Token | Light hex | α | Light Flutter | Dark hex | α | Dark Flutter | Role | Line (L / D) |
|---|---|---|---|---|---|---|---|---|
| `--paper` | #E6E5E4 | 1 | `0xFFE6E5E4` | #152832 | 1 | `0xFF152832` | Page canvas under the gradient; `html` background | 17 / 89 |
| `--canvas` | #E7E5E3 | 1 | `0xFFE7E5E3` | #172C35 | 1 | `0xFF172C35` | End stop of the `.sheet-glass` gradient only | 18 / 90 |
| `--sheet` | #FAF9F8 | 1 | `0xFFFAF9F8` | #213741 | 1 | `0xFF213741` | Opaque: dialogs, menus, popovers | 19 / 91 |
| `--surface` | #FAF9F8 | 1 | `0xFFFAF9F8` | #213741 | 1 | `0xFF213741` | Opaque surface (same value as `--sheet`) | 27 / 97 |
| `--surface-2` | #FFFFFF | 0.361 | `0x5CFFFFFF` | #FFFFFF | 0.039 | `0x0AFFFFFF` | Soft glass fill: table rows, chips, icon discs | 28 / 98 |
| `--surface-3` | #59717C | 0.078 | `0x1459717C` | #FFFFFF | 0.071 | `0x12FFFFFF` | Sunken tint: bar tracks, skeletons | 29 / 99 |
| `--hover` | #FFFFFF | 0.612 | `0x9CFFFFFF` | #FFFFFF | 0.071 | `0x12FFFFFF` | Hover fill | 30 / 100 |
| `--chip` | #FFFFFF | 0.812 | `0xCFFFFFFF` | #FFFFFF | 0.102 | `0x1AFFFFFF` | Defined but unused | 31 / 101 |
| `--glass` | #FFFFFF | 0.251 | `0x40FFFFFF` | #213B48 | 0.400 | `0x66213B48` | Frosted card and sidebar rail fill | 32 / 102 |
| `--gray-soft` | #FFFFFF | 0.361 | `0x5CFFFFFF` | #FFFFFF | 0.039 | `0x0AFFFFFF` | Defined but unused (same as `--surface-2`) | 75 / 138 |

### 2.4 Text **[V]**

| Token | Light hex | Light Flutter | Dark hex | Dark Flutter | Role | Line (L / D) |
|---|---|---|---|---|---|---|
| `--ink` | #25343B | `0xFF25343B` | #EEF4F6 | `0xFFEEF4F6` | Primary text | 43 / 111 |
| `--ink-2` | #3A4950 | `0xFF3A4950` | #D3DEE2 | `0xFFD3DEE2` | Secondary text | 44 / 112 |
| `--muted` | #575C60 | `0xFF575C60` | #BDCBD1 | `0xFFBDCBD1` | Muted text. Light value was darkened from the prototype's `#62676b` to keep ≥ 4.5:1 (`app.css:45-46`) | 47 / 113 |
| `--heading` | #123B53 | `0xFF123B53` | #E5F0F4 | `0xFFE5F0F4` | Every `h1` (`app.css:237-239`), brand wordmark. Same value as `--navy` | 48 / 114 |
| `--slate` | #53667F | `0xFF53667F` | #B0BED1 | `0xFFB0BED1` | Text of the "gray" pill | 49 / 115 |
| placeholder = `muted` at 80% | #575C60 α0.80 | `0xCC575C60` | #BDCBD1 α0.80 | `0xCCBDCBD1` | `placeholder:text-muted/80` — `resources/js/components/ui/form.tsx:8` | — |

### 2.5 Borders, dividers, focus, scrim **[V]**

| Token | Light hex | α | Light Flutter | Dark hex | α | Dark Flutter | Role | Line (L / D) |
|---|---|---|---|---|---|---|---|---|
| `--rim` | #FFFFFF | 0.722 | `0xB8FFFFFF` | #B1CBD0 | 0.224 | `0x39B1CBD0` | The glass border on cards, fields, pills (1px or 1.5px) | 38 / 107 |
| `--line` | #8796A3 | 0.125 | `0x208796A3` | #B1CBD0 | 0.141 | `0x24B1CBD0` | Interior hairlines / dividers | 39 / 108 |
| `--line-strong` | #8796A3 | 0.278 | `0x478796A3` | #B1CBD0 | 0.302 | `0x4DB1CBD0` | Stronger divider, chart grid, switch-off track | 40 / 109 |
| `--ring` | #A84731 | 1 | `0xFFA84731` | #FFB19B | 1 | `0xFFFFB19B` | Focus outline: `2px solid`, offset 3px (`app.css:251-254`) | 77 / 140 |
| `--backdrop` | #243E4D | 0.212 | `0x36243E4D` | not redefined → same | 0.212 | `0x36243E4D` | Modal scrim (plus an 8px blur) | 78 |

Border widths: 1px on `.glass` and `.raised`; 1.5px on `.panel`, `.field`, `.sheet-glass`, menus and
popovers — `app.css:307,314,324,331,529`; `resources/js/components/ui/overlay.tsx:143,192` **[V]**.

### 2.6 Semantic status colours **[V]**

| Token | Light hex | α | Light Flutter | Dark hex | α | Dark Flutter | Role | Line (L / D) |
|---|---|---|---|---|---|---|---|---|
| `--ok` | #08725C | 1 | `0xFF08725C` | #6ADDB6 | 1 | `0xFF6ADDB6` | Success | 66 / 129 |
| `--ok-soft` | #08725C | 0.090 | `0x1708725C` | #6ADDB6 | 0.122 | `0x1F6ADDB6` | Success tint | 67 / 130 |
| `--warn` | #855006 | 1 | `0xFF855006` | #F8C479 | 1 | `0xFFF8C479` | Warning | 68 / 131 |
| `--warn-soft` | #855006 | 0.090 | `0x17855006` | #F8C479 | 0.122 | `0x1FF8C479` | Warning tint | 69 / 132 |
| `--bad` | #A13D39 | 1 | `0xFFA13D39` | #FFAAA3 | 1 | `0xFFFFAAA3` | Danger / error | 70 / 133 |
| `--bad-soft` | #A13D39 | 0.090 | `0x17A13D39` | #FFAAA3 | 0.122 | `0x1FFFAAA3` | Danger tint | 71 / 134 |
| `--violet` | #6445A0 | 1 | `0xFF6445A0` | #C8B2FF | 1 | `0xFFC8B2FF` | Violet tone | 73 / 136 |
| `--violet-soft` | #6445A0 | 0.090 | `0x176445A0` | #C8B2FF | 0.122 | `0x1FC8B2FF` | Violet tint | 74 / 137 |
| `--pt-black` | #1C262B | 1 | `0xFF1C262B` | #070C0F | 1 | `0xFF070C0F` | Attendance "absent" dot only | 72 / 135 |
| info = `--harbor` | #A84731 | 1 | `0xFFA84731` | #FFB19B | 1 | `0xFFFFB19B` | **"Info" is terracotta, not blue** (comment at `app.css:62`) | 62 / 126 |

> There is **no blue** in the palette. Do not map "info" to Material blue in Flutter.

### 2.7 The seven status tones **[V]**

Tone names: `'ok' | 'warn' | 'bad' | 'info' | 'violet' | 'gray' | 'ember'` — `resources/js/lib/catalog.ts:159`.

A status pill does **not** have a coloured background. Every tone uses the same neutral
`--field-glass` gradient (§2.9) with border `#83939b25` (#83939B 14.5%, `0x2583939B`); only the
text and the 5px leading dot take the tone colour — `resources/js/components/ui/feedback.tsx:9-33`.
The matching `-soft` token is listed because it is the tint the palette provides for filled uses.

| Tone | Foreground token (pill text + dot) | Light fg | Dark fg | Pill background | Soft tint token (L α / D α) | Kanban lane dot (`kanban.tsx:29-31`) | Callout start rule (`feedback.tsx:144-152`) |
|---|---|---|---|---|---|---|---|
| ok | `--ok` | #08725C | #6ADDB6 | `--field-glass` | `--ok-soft` (0.090 / 0.122) | `--ok` | `--ok` |
| warn | `--warn` | #855006 | #F8C479 | `--field-glass` | `--warn-soft` (0.090 / 0.122) | `--warn` | `--warn` |
| bad | `--bad` | #A13D39 | #FFAAA3 | `--field-glass` | `--bad-soft` (0.090 / 0.122) | `--bad` | full border #C26855 33.3% (`0x55C26855`), bg #D47860 6.3% (`0x10D47860`), text `--bad` |
| info | `--harbor` | #A84731 | #FFB19B | `--field-glass` | `--harbor-soft` (0.102 / 0.122) | `--harbor` | `#D3836E` (literal) |
| violet | `--violet` | #6445A0 | #C8B2FF | `--field-glass` | `--violet-soft` (0.090 / 0.122) | `--violet` | `--violet` |
| gray | `--slate` | #53667F | #B0BED1 | `--field-glass` | not used (`--gray-soft` is defined but unused) | `--line-strong` | `--line-strong` |
| ember | `--ember-strong` | #A84731 | #FFB19B | `--field-glass` | `--ember-soft` (0.122 / 0.141) | `--ember` (#ED795F / #F08A70) | `#D3836E` (literal) |

`info` and `ember` pills are the same colour in both themes.

Other fixed tone sequences **[V]**:

| Use | Sequence | Source |
|---|---|---|
| Avatar initials (stable hash of the name, 0..3) | `harbor`, `ok`, `violet`, `warn` | `feedback.tsx:59`; `resources/js/lib/utils.ts:25-29` |
| KPI icon (card index mod 4) | `ember-strong`, `ok`, `violet`, `warn` | `resources/js/features/dashboard/kpi-strip.tsx:21,53` |
| Attendance day fills | green `--ok`; red `--bad`; black `--pt-black` (+1px `line-strong` ring in dark); excused `--surface-3` + inset ring `ok` 60%; leave `--harbor-soft` + inset ring `harbor` 40%; off `--surface-3`; pending dashed `line-strong`; future `line` border. Text on green/red is white (dark: `--paper`), on black white | `resources/js/features/hr/discipline.tsx:142-159` |

### 2.8 Chart palette **[V]**

Categorical series, in order — `resources/js/features/marketing/ads-charts.tsx:7`:

| # | Token | Light | Light Flutter | Dark | Dark Flutter |
|---|---|---|---|---|---|
| 1 | `--ember` | #ED795F | `0xFFED795F` | #F08A70 | `0xFFF08A70` |
| 2 | `--ok` | #08725C | `0xFF08725C` | #6ADDB6 | `0xFF6ADDB6` |
| 3 | `--warn` | #855006 | `0xFF855006` | #F8C479 | `0xFFF8C479` |
| 4 | `--violet` | #6445A0 | `0xFF6445A0` | #C8B2FF | `0xFFC8B2FF` |
| 5 | `--navy-2` | #1A4A66 | `0xFF1A4A66` | #CFE0E6 | `0xFFCFE0E6` |
| 6 | `--bad` | #A13D39 | `0xFFA13D39` | #FFAAA3 | `0xFFFFAAA3` |
| 7 | `--harbor` | #A84731 | `0xFFA84731` | #FFB19B | `0xFFFFB19B` |
| 8 | `--muted` | #575C60 | `0xFF575C60` | #BDCBD1 | `0xFFBDCBD1` |

Chart details **[V]**:

| Chart | Values | Source |
|---|---|---|
| Trend (area) | height 224px; stroke `--ember` width 2, monotone; fill vertical gradient ember 28% → 2% opacity; horizontal grid only, `--line-strong`, dash `3 5`; ticks `--muted` 12px, no axis lines; active dot r 6, stroke 2.4 `--ember-strong`, fill `--sheet`; animation off; tooltip card radius 14px, 1.5px rim, `--sheet`, `shadow-lift`. Rendered LTR with reversed X axis and right-side Y axis in RTL | `resources/js/features/dashboard/charts.tsx:31-83` |
| Bar list | label 13.6px muted; track 8px high, radius 10px, `--surface-3`; fill `linear-gradient(90deg, #143F58, #ED9275)` (`app.css:510-512`); width animates 700ms ease-out; value 13.6px bold tabular | `charts.tsx:90-130` |
| Ads charts | ticks 11px muted; spend bars `--navy-2` radius 5 top, max width 22; leads line `--ok` width 2.2; CPL bars `--warn`; ROAS bars `--ok`; donut inner 58% / outer 92%, stroke `--sheet` 2 | `ads-charts.tsx:9-13,48-49,78-79,99` |
| Funnel | impressions `--navy-2`, clicks `--ember`, leads `--ok`, qualified `--violet`, deals `--warn`; 10px pill bars on `--surface-3` | `ads-charts.tsx:123-129` |
| Percent mini-bar / rating | track 6px × 56px `--surface-3`, fill `--ember`; stars `--ember` 14px, empty at 30% opacity | `resources/js/components/records/display.tsx:96-98,104-108` |
| Points ring (HR) | SVG stroke 9, track `--surface-3`, progress `--ok`, round caps, 700ms ease-out | `discipline.tsx:222-240` |

### 2.9 Gradients — exact stops **[V]**

CSS angles: `0deg` points up and angles run clockwise, so `145deg` points to the lower right
(direction vector ≈ x 0.574, y 0.819). **[I]** In Flutter use `LinearGradient` with
`begin: Alignment(-0.574, -0.819), end: Alignment(0.574, 0.819)` as a starting point; CSS sizes the
gradient line to the box corners, so compare visually.

Notation: `#RRGGBB p%` is that colour at p% alpha; `→ transparent N%` is the CSS stop
`transparent N%`; "at 60%" is a stop position.

| Gradient | Light | Dark | Line (L / D) |
|---|---|---|---|
| `--page-bg` (on `body`, `background-attachment: fixed`) | 1. `radial-gradient(ellipse at 15% 98%, #EE9C7D 52.2% → transparent 48%)` (`0x85EE9C7D`) · 2. `radial-gradient(ellipse at 88% 95%, #426883 32.2% → transparent 55%)` (`0x52426883`) · 3. `radial-gradient(ellipse at 30% 20%, #E8D2BB 37.6% → transparent 50%)` (`0x60E8D2BB`) · 4. solid #E6E5E4 | 1. `radial-gradient(ellipse at 10% 95%, #9C5B3C 26.7% → transparent 50%)` (`0x449C5B3C`) · 2. `radial-gradient(ellipse at 90% 98%, #3A7A96 34.9% → transparent 55%)` (`0x593A7A96`) · 3. solid #152832 (two radial layers only) | 20-24 / 92-95 |
| `--inner-glass` (145°) | white 50.2% (`0x80FFFFFF`) → white 20.8% at 60% (`0x35FFFFFF`) → #B8CCD8 17.3% (`0x2CB8CCD8`) | white 4.3% (`0x0BFFFFFF`) → white 1.6% at 60% (`0x04FFFFFF`) → #ED795F 3.5% (`0x09ED795F`) | 33 / 103 |
| `--field-glass` (145°) | white 74.1% (`0xBDFFFFFF`) → white 43.9% (`0x70FFFFFF`) | white 6.3% (`0x10FFFFFF`) → white 2.4% (`0x06FFFFFF`) | 34 / 104 |
| `--raised-glass` (145°) | #FAF9F8 opaque → white 36.1% (`0x5CFFFFFF`) | #213741 opaque → white 3.9% (`0x0AFFFFFF`) | 35 / 105 |
| `.btn-primary` (145°) | #B65B43 → #913C29 | #FFC0A9 → #EF9274 | 343 / 352 |
| `.sheet-glass` (145°) | `--sheet` #FAF9F8 → `--canvas` #E7E5E3 | #213741 → #172C35 | 530 |
| `.bar-fill` (90°) | #143F58 → #ED9275 | same (no override) | 511 |
| `.hero` (120°) | `--surface-2` → #D9AC99 18.8% (`0x30D9AC99`) | `--surface-2` (dark) → same literal | 436 |
| `.page-heading::before` | `radial-gradient(ellipse at 90% 100%, #ED795F 15.7% → transparent 70%)` (`0x28ED795F`), 36% wide on the inline-end side | same (no override) | 418-427 |
| `.assistant-panel` (160°) | white 28.6% (`0x49FFFFFF`) → #C9D9DF 31.4% (`0x50C9D9DF`) | white 2.4% (`0x06FFFFFF`) → #AD624D 9.8% (`0x19AD624D`) | 521 / 524 |
| `.brand-orb` | `radial-gradient(circle at 32% 28%, #FAE5CB, #F4A787 33%, #E7755D 55%, #A44C39 73%, #264C60 100%)`; border white 53.3%; shadow `inset -3px -3px 7px #fff9, inset 3px 3px 12px #fff7, 0 8px 24px #e280632c` | same | 378-383 |
| `.empty-orb` (66×66) | `radial-gradient(circle at 30% 25%, white 46.7%, #E8B4A8 33.3%, #ADC2CF 43.9%)`; border `2px solid` white 53.3%; shadow `inset 0 1px 5px #fff9, 0 9px 22px #b7765619` | same | 385-395 |
| Trend chart area fill | `--ember` 28% → 2% opacity, vertical | same rule, dark ember | `charts.tsx:36-39` |
| Outgoing chat bubble (145°) | #F1B19C 18.8% (`0x30F1B19C`) → `--surface-2` | same literal | `resources/js/features/comms/inbox-page.tsx:536` |

The dashboard hero art (cube, orbits, orbs, grid — `app.css:440-507`) is decorative CSS; its
literals are listed in §12.1.

### 2.10 Transparency and blur values **[V]**

| Surface | Fill | Border | Blur | Line |
|---|---|---|---|---|
| `.glass` | `--glass` | 1px `--rim` | `backdrop-filter: blur(20px) saturate(1.17)` | 305-310 |
| `.panel` | `--inner-glass` | 1.5px `--rim`, radius 28px | `backdrop-filter: blur(18px)` | 313-319 |
| `.raised` | `--raised-glass` | 1px `--rim` | none | 322-326 |
| `.field` | `--field-glass` | 1.5px `--rim` | none (inset highlight `inset 0 1px 1px #fff4`) | 329-334 |
| `.hero` | `linear-gradient(120deg, --surface-2, #d9ac9930)` | 1px `--rim`, radius 30px | `backdrop-filter: blur(20px) saturate(1.17)` | 430-439 |
| `.sheet-glass` | `linear-gradient(145deg, --sheet, --canvas)` (opaque) | 1.5px `--rim` | `backdrop-filter: blur(32px)` | 528-533 |
| Modal scrim | `--backdrop` | — | `backdrop-blur-[8px]` | `overlay.tsx:14-15` |

Derived alpha tints used through Tailwind opacity modifiers / `color-mix` (**[V]** usage, **[I]**
mechanism — alpha is multiplied):

| Use | Light | Dark | Source |
|---|---|---|---|
| Menu / command item highlight `bg-ink/[.06]` | #25343B 6% (`0x0F25343B`) | #EEF4F6 6% (`0x0FEEF4F6`) | `overlay.tsx:156,173`; `command-palette.tsx:88,115` |
| Checkbox / switch focus ring `ring-ember/30` | #ED795F 30% | #F08A70 30% | `form.tsx:74,90` |
| Active date-range button, droppable lane `border-ember/50` | #ED795F 50% | #F08A70 50% | `records-page.tsx:271`; `kanban.tsx:128` |
| Droppable lane `bg-ember-soft/40` / hovered `/70` | #ED795F 4.9% / 8.5% | #F08A70 5.6% / 9.9% | `kanban.tsx:128-129` |
| Lead tiles (email / WhatsApp / source / campaign) | `--bad` 8%, `--ok` 10%, `--navy-2` 9%, `--warn` 10% | same percentages of the dark tokens | `kanban.tsx:203,214,221,222` |
| Internal note in inbox | border `--warn` 40%, bg `--warn-soft` at 50% | same | `inbox-page.tsx:533,628` |

### 2.11 Shadows **[V]**

| Token | Light (`app.css:80-83`) | Dark (`app.css:142-145`) |
|---|---|---|
| `--shadow-1` | `inset 0 1px 1px #fff9` (white 60%) + `0 8px 20px #28333c04` (#28333C 1.6%) | `inset 0 1px 1px #fff1` (white 6.7%) + `0 8px 20px #0001` (black 6.7%) |
| `--shadow-lift` | `0 10px 22px #33434f12` (#33434F 7.1%) | `0 10px 22px #0003` (black 20%) |
| `--shadow-panel` | `inset 0 1px 1px #fff6` (white 40%) + `0 10px 24px #24405204` (#244052 1.6%) | identical to light (line 144) |
| `--shadow-pop` | `0 28px 90px #182d4233` (#182D42 20%) + `inset 0 1px #fff9` (white 60%) | `0 28px 90px #0000004d` (black 30.2%) + `inset 0 1px #fff1` (white 6.7%) |

`--shadow-panel` is only consumed by `.panel` (`app.css:317`). The Flutter translation is in §6.3.

### 2.12 Module colours

There are **no per-module colours** **[V]**. The sidebar rail is `--glass`; the active module row is
`.raised` with a 1.5px rim and a `--ember` icon; the active page is bold `--ember-strong`; inactive
pages are `--muted` — `resources/js/components/layout/sidebar.tsx:82,88,121-125,139-140`. Flutter must
not introduce a colour per module.

---

## 3. Proposed semantic mapping — web token → `AppColors` **[R]**

One `ThemeExtension<AppColors>` with a light and a dark instance. Field names are proposals; values
are the exact web values from §2.

| Web token | `AppColors` field | Light | Dark |
|---|---|---|---|
| `--paper` | `background` | `0xFFE6E5E4` | `0xFF152832` |
| `--canvas` | `backgroundAlt` | `0xFFE7E5E3` | `0xFF172C35` |
| `--sheet` / `--surface` | `surface` | `0xFFFAF9F8` | `0xFF213741` |
| `--surface-2` | `surfaceSoft` | `0x5CFFFFFF` | `0x0AFFFFFF` |
| `--surface-3` | `surfaceSunken` | `0x1459717C` | `0x12FFFFFF` |
| `--hover` | `surfacePressed` (touch highlight replaces hover) | `0x9CFFFFFF` | `0x12FFFFFF` |
| `--glass` | `glass` | `0x40FFFFFF` | `0x66213B48` |
| `--rim` | `glassBorder` | `0xB8FFFFFF` | `0x39B1CBD0` |
| `--line` | `divider` | `0x208796A3` | `0x24B1CBD0` |
| `--line-strong` | `dividerStrong` | `0x478796A3` | `0x4DB1CBD0` |
| `--ink` | `textPrimary` | `0xFF25343B` | `0xFFEEF4F6` |
| `--ink-2` | `textSecondary` | `0xFF3A4950` | `0xFFD3DEE2` |
| `--muted` | `textMuted` | `0xFF575C60` | `0xFFBDCBD1` |
| `--heading` | `textHeading` | `0xFF123B53` | `0xFFE5F0F4` |
| `--ember` | `accent` | `0xFFED795F` | `0xFFF08A70` |
| `--ember-strong` / `--harbor` | `accentStrong` (also `link`, `info`) | `0xFFA84731` | `0xFFFFB19B` |
| `--ember-soft` | `accentSoft` | `0x1FED795F` | `0x24F08A70` |
| `--harbor-soft` | `infoSoft` | `0x1AA84731` | `0x1FFFB19B` |
| `--on-accent` | `onAccent` | `0xFFFFFFFF` | `0xFF152C39` |
| `--navy` | `inverseSurface` | `0xFF123B53` | `0xFFE5F0F4` |
| `--navy-2` | `inverseSurfaceAlt` (chart navy) | `0xFF1A4A66` | `0xFFCFE0E6` |
| `--navy-ink` | `onInverseSurface` | `0xFFEEF4F6` | `0xFF152C39` |
| `--navy-muted` | `onInverseSurfaceMuted` | `0xFFBDCBD1` | `0xFF4B5F68` |
| `--ok` / `--ok-soft` | `success` / `successSoft` | `0xFF08725C` / `0x1708725C` | `0xFF6ADDB6` / `0x1F6ADDB6` |
| `--warn` / `--warn-soft` | `warning` / `warningSoft` | `0xFF855006` / `0x17855006` | `0xFFF8C479` / `0x1FF8C479` |
| `--bad` / `--bad-soft` | `danger` / `dangerSoft` | `0xFFA13D39` / `0x17A13D39` | `0xFFFFAAA3` / `0x1FFFAAA3` |
| `--violet` / `--violet-soft` | `violet` / `violetSoft` | `0xFF6445A0` / `0x176445A0` | `0xFFC8B2FF` / `0x1FC8B2FF` |
| `--slate` | `toneGray` | `0xFF53667F` | `0xFFB0BED1` |
| `--pt-black` | `attendanceAbsent` | `0xFF1C262B` | `0xFF070C0F` |
| `--ring` | `focusRing` | `0xFFA84731` | `0xFFFFB19B` |
| `--backdrop` | `scrim` | `0x36243E4D` | `0x36243E4D` |
| `.btn-primary` gradient start / end | `primaryButtonStart` / `primaryButtonEnd` | `0xFFB65B43` / `0xFF913C29` | `0xFFFFC0A9` / `0xFFEF9274` |
| `.btn-primary` text | `onPrimaryButton` | `0xFFFFFFFF` | `0xFF152C39` |
| `.btn-primary` border | `primaryButtonBorder` | `0xFFCA8067` | `0xFFCA8067` |
| `.btn-primary:hover` | `primaryButtonPressed` | `0xFF963E2A` | `0xFFF6A58A` |
| `.btn-danger` border | `dangerButtonBorder` | `0x2EBD5944` | `0x2EBD5944` |
| pill border literal | `pillBorder` | `0x2583939B` | `0x2583939B` (no dark variant in source) |

Gradients (`pageBackground`, `innerGlass`, `fieldGlass`, `raisedGlass`, `sheetGlass`, `barFill`) and
shadows belong in the same extension or a sibling `AppDecorations` extension, using the stops in §2.9
and §6.3. `--chip` and `--gray-soft` are unused on the web and can be left out. Material
`ColorScheme` should be derived from these fields (e.g. `primary = accentStrong`,
`surface = surface`, `error = danger`) so stock widgets do not introduce foreign colours.

---

## 4. Stage → tone table **[V]**

`resources/js/lib/catalog.ts:139-157`. A record's status is an index into a stage set; the tone is
looked up by that index. Fallback for an unknown set or index is `gray` (`catalog.ts:161`:
`tones[stageKey]?.[index] ?? 'gray'`). Flutter must reproduce this table exactly — the API does not
send colours.

| Stage key | Index 0 | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|---|
| `active` | ok | warn | info | gray | | | |
| `tasks` | gray | info | ok | | | | |
| `deals` | gray | info | info | violet | warn | ok | bad |
| `tickets` | info | violet | info | warn | ok | gray | |
| `approval` | gray | warn | ok | bad | | | |
| `project` | gray | info | warn | bad | ok | | |
| `invoice` | gray | info | warn | ok | | | |
| `adStatus` | ok | warn | info | gray | | | |
| `leadTemp` | bad | warn | info | | | | |
| `leadFit` | ok | bad | | | | | |
| `release` | gray | info | ok | bad | | | |
| `priority` | gray | info | warn | bad | | | |
| `health` | ok | warn | bad | | | | |
| `attendance` | ok | warn | info | | | | |
| `notification` | info | gray | | | | | |
| `changes` | gray | violet | warn | ok | info | ok | gray |
| `creative` | gray | info | warn | ok | | | |

Stage sets that exist in `resources/erp/catalog.json` but have no tone list, and therefore always
render gray: `fileCategory`, `channel`, `leaveType`, `adPlatform` **[V]**. The `ember` tone is in the
type but is not used by this table.

---

## 5. Typography

### 5.1 Families

| Family | Use | Source |
|---|---|---|
| **IBM Plex Sans Arabic** | The UI font for **both Arabic and English**. Stack: `'IBM Plex Sans Arabic', 'Segoe UI', Tahoma, system-ui, sans-serif` | `app.css:150` **[V]** |
| **IBM Plex Mono** | Stack `'IBM Plex Mono', ui-monospace, 'Cascadia Mono', monospace`. Used exactly once (`resources/js/features/admin/exchange-page.tsx:925`) | `app.css:151` **[V]** |
| `system-ui` | Deliberately used for a few Latin micro-labels: brand wordmark and tagline, record codes, count badge, hero stamp | `sidebar.tsx:22,25`; `app.css:297`; `feedback.tsx:41` **[V]** |

- There is no separate Latin UI font. IBM Plex Sans Arabic ships Latin glyphs, so English renders in
  the same face **[I]**.
- Fonts come from the npm packages `@fontsource/ibm-plex-sans-arabic` and `@fontsource/ibm-plex-mono`
  (`^5.2.6`, lock 5.3.0) — `package.json:14-15` **[V]**. No Google Fonts link, no `@font-face`, no font
  files in the repo **[V]**.
- **Licence:** IBM Plex is published under the SIL Open Font License 1.1 **[I]** — not verified from
  the package because `node_modules` is not installed. Confirm from the official IBM Plex release
  before bundling (see `ASSETS_INVENTORY.md`).
- Body: `line-height: 1.55`, `font-feature-settings: 'kern' 1`, antialiased — `app.css:221-228` **[V]**.

### 5.2 Weights **[V]**

| Weight | Imported (`main.tsx:1-7`) | Uses in `resources/js` | Note |
|---|---|---|---|
| 300 Light | yes | 0 (`font-light` never used) | Not needed in Flutter |
| 400 Regular | yes | `font-normal` ×10 + default body | |
| 500 Medium | yes | `font-medium` ×84 | |
| 600 SemiBold | yes | `font-semibold` ×154 | Dominant emphasis weight |
| 700 Bold | yes | `font-bold` ×37 | Headings, figures |
| Mono 400 / 500 | yes / yes | one `font-mono` use at default weight | Mono 500 unused |

### 5.3 Declared type scale **[V]**

`app.css:201-211` — "ratio 1.2 from a 14px body". The app overrides only the sizes; the
line-heights are Tailwind 4's defaults for the utilities that have one **[I]** (not verified by a
build).

| Utility | rem | px | Line-height **[I]** | Uses |
|---|---|---|---|---|
| `text-2xs` | 0.6875 | 11 | inherits (body 1.55) | 4 |
| `text-xs` | 0.75 | 12 | 1.333 | 64 |
| `text-sm` | 0.8125 | 13 | 1.4286 | 192 |
| `text-base` | 0.875 | 14 | 1.5 | 38 |
| `text-md` | 1 | 16 | inherits | 24 |
| `text-lg` | 1.2 | 19.2 | 1.5556 | 3 |
| `text-xl` | 1.44 | 23.04 | 1.4 | 3 |
| `text-2xl` | 1.728 | 27.648 | 1.3333 | 1 |
| `text-3xl` | 2.0736 | 33.178 | 1.2 | 0 |
| `text-4xl` | 2.488 | 39.808 | 1.1111 | 1 |

### 5.4 Actual sizes by role **[V]**

Sizes are what the web renders at phone width first, then the larger breakpoint where it differs.

| Role | Size (px) | Weight | Line-height | Other | Source |
|---|---|---|---|---|---|
| Body default | 14 | 400 | 1.55 | `--ink` | `app.css:222-225` |
| Dashboard title (topbar) | 24 → clamp(27, 3.8vw, 47) from lg | 700 | 1.25 | tracking −0.02em; LTR −0.045em | `topbar.tsx:24` |
| Page name in topbar (lg+ only) | 18.4 | 500 | — | `--muted` | `topbar.tsx:109` |
| List-page H1 | clamp(26.4, 2.7vw, 41.6) | 700 | 1.3 | tracking −0.025em, `--heading` | `page-header.tsx:50` |
| Page lead | 13.6 | 400 | 1.6 | `--muted` | `page-header.tsx:51` |
| Breadcrumb / breadcrumb link | 11.36 / 13.6 | 400 / 700 | — | muted / `--harbor` | `page-header.tsx:28,33` |
| Dashboard hero H1 | 23.68 → clamp(27.2, 3.7vw, 44) from sm | 700 | 1.13 (RTL 1.38) | tracking −0.035em (RTL normal) | `dashboard-page.tsx:151` |
| Hero eyebrow | 12 | 700 | — | tracking 0.05em, `--ember-strong`, 6px ember dot | `dashboard-page.tsx:147-148` |
| Hero lead | 12.8 → 15.68 from sm | 400 | — | muted | `dashboard-page.tsx:152` |
| Panel title (h2) | 18.56 | 600 | normal | | `dashboard-page.tsx:183` |
| Panel subtitle | 13.44 | 400 | — | muted | `dashboard-page.tsx:184` |
| Panel action link | 13.6 | 700 | — | `--harbor` | `dashboard-page.tsx:187` |
| Dialog title | 21.6 | 700 | snug | | `overlay.tsx:43` |
| Sheet title | 18.4 → 21.6 from sm | 700 | snug | | `overlay.tsx:117` |
| Record section heading (h3) | 16 | 700 | — | | `record-sheet.tsx:200` |
| Detail label / value | 12.96 / 14 | 400 / 500 | — / 1.7 | label muted | `record-sheet.tsx:280-281` |
| Form label | 13.6 | 600 | — | required `*` in `--ember-strong` | `form.tsx:52` |
| Form hint / error | 12 / 13 | 400 | 1.7 / — | muted / `--bad` | `form.tsx:58,62` |
| Input text | 14 | 400 | — | | `form.tsx:8` |
| Button sm / md / lg | 13 / 14 / 16 | 600 | — | | `button.tsx:12,26-28` |
| Table header | 12.8 | 600 | — | muted | `record-table.tsx:53,73` |
| Table cell / name cell | 14 / 14 | 400 / 600 | — / 1.55 | `--ink-2` / `--ink` | `record-table.tsx:72,102,110` |
| Record code | 10.72 | 500 | 1.4 | system-ui, tracking 0.05em, muted, always LTR-isolated | `app.css:296-302` |
| Pagination line / buttons | 13.44 / 13.12 | 400 | — | muted | `record-table.tsx:127,130` |
| Filter label | 12.96 | 500 | — | muted | `records-page.tsx:255-256` |
| Pill / status chip | 12 | 600 | — | | `feedback.tsx:24` |
| Count badge | 9 | 700 | 14px | system-ui | `feedback.tsx:41` |
| KPI label | 12.48 → 13.92 from sm | 600 | — | muted | `kpi-strip.tsx:58` |
| KPI figure | clamp(20, 2.5vw, 27.52) | 700 | 1.05 | tracking −0.03em, tabular | `kpi-strip.tsx:65` |
| KPI currency suffix | 10.56 | 500 | — | muted | `kpi-strip.tsx:67` |
| Sidebar module row / page link / caption | 14.56 / 12.64 / 11.2 | 500 / 400 (active 700) / 400 | — | caption tracking 0.035em | `sidebar.tsx:96,121,139-140` |
| Brand wordmark / tagline | 19.84 / 8.32 | 700 / 700 | 1.15 / — | system-ui; tracking −0.035em / 0.12em | `sidebar.tsx:22-25` |
| Kanban lane title / card title | 14.4 / 14 | 600 / 600 | — / snug | card title `--ember-strong`, 2-line clamp | `kanban.tsx:102,164` |
| Segmented option | 13.12 | 400 (active 600) | — | | `segmented.tsx:45-47` |
| Callout | 13.6 | 400 | 1.8 | | `feedback.tsx:158` |
| Empty state title / body | 20.8 / 14.4 | 700 / 400 | normal / 1.8 | body muted, max 49ch | `feedback.tsx:120-121` |
| Tooltip | 13 | 400 | — | | `overlay.tsx:206` |
| Menu item / menu label | 14 / 13 | 400 | — | label muted | `overlay.tsx:156,167` |
| Command input | 16 | 400 | — | | `command-palette.tsx:68` |
| Auth headline | 39.8 | 700 | 1.15 | `--heading` | `auth-layout.tsx:51` |
| Auth lead / card title / card lead | 16 / 27.6 / 14 | 400 / 700 / 400 | relaxed / — / — | `--ink-2` / — / muted | `auth-layout.tsx:53,71,72` |
| Chart axis ticks | 12 (dashboard), 11 / 10 (ads) | — | — | muted | `charts.tsx:47,55`; `ads-charts.tsx:9,69` |

**The scale is declared but mostly bypassed.** Roughly 45 distinct ad-hoc font sizes are used next
to the 10 tokens (`.8rem` ×26, `.9rem` ×23, `.82rem` ×18, `.88rem` ×16, `.84rem` ×16, `.78rem` ×12,
`.74rem` ×12, `.85rem` ×9, `.81rem` ×9, `.72rem` ×9, `.7rem` ×8, `.68rem` ×6 … plus several
`clamp()`s) **[V]**.

### 5.5 Numbers, digits, dates, currency **[V]**

| Rule | Value | Source |
|---|---|---|
| Digits | **Latin digits (0–9) in Arabic too.** Locale tag `ar-EG-u-nu-latn` for Arabic, `en-GB` for English | `resources/js/lib/i18n.ts:22-24` |
| Tabular figures | `font-variant-numeric: tabular-nums` on `.tabular`; numbers and money are wrapped in `<bdi class="tabular">` (120 uses) | `app.css:265-268`; `display.tsx:90-118` |
| Currency label | `ج.م.` (Arabic) / `EGP` (English), after the number with a space | `i18n.ts:37,51-54` |
| Compact numbers | ≥ 1,000,000 → `x.x مليون` / `x.xM`; ≥ 10,000 → `x.x ألف` / `x.xk` | `i18n.ts:55-60` |
| Dates | `{day:'numeric', month:'short', year:'numeric'}`; date-time `{day, month:'short', hour:'numeric', minute:'2-digit'}`; relative time `numeric:'auto'` | `i18n.ts:34-36,72-82` |
| Typed date input | `DD/MM/YYYY`, forced LTR | `resources/js/components/records/date-input.tsx:6-13,72` |
| Empty value | `—` in muted | `display.tsx:66`; `i18n.ts:48` |
| Always LTR | email, phone, URL, password, record codes, date inputs | `display.tsx:143,149,173`; `login-page.tsx:44,50`; `app.css:300-301` |

Flutter **[R]**: `FontFeature.tabularFigures()` on every numeric style; format numbers so that
Arabic never shows Arabic-Indic digits (how Dart `intl` behaves for `ar` / `ar_EG` must be checked in
Phase 1 **[?]**); wrap LTR-only values in `Directionality(textDirection: TextDirection.ltr)`.

### 5.6 RTL / LTR rules **[V]**

- Default locale `ar`, direction RTL — `resources/js/lib/ui-store.ts:20`; `app.blade.php:2`. Language
  toggle shows `EN` / `عربي` — `topbar.tsx:154-162`.
- Layout uses logical properties (`ps-/pe-`, `ms-/me-`, `start-/end-`, `border-s`, `text-start`) —
  e.g. `form.tsx:21,24`; `record-table.tsx:18`. Flutter equivalent: `EdgeInsetsDirectional`,
  `AlignmentDirectional`, `BorderRadiusDirectional` everywhere **[R]**.
- Negative letter-spacing is **relaxed for Arabic**: hero H1 `rtl:leading-[1.38] rtl:tracking-normal`
  (`dashboard-page.tsx:151`); topbar title `ltr:tracking-[-.045em]` (`topbar.tsx:24`);
  `:lang(en) h1, h2 { letter-spacing: -0.015em }` is the only `:lang()` rule (`app.css:241-244`).
  Flutter: apply negative `letterSpacing` only when the locale is English **[R]**.
- Directional icons are mirrored in RTL (`rtl:-scale-x-100` ×11, `rtl:rotate-180` ×4): ArrowRight,
  LogIn, Send, PanelLeft*, CornerDownLeft — `kpi-strip.tsx:56`; `sidebar.tsx:166`; `login-page.tsx:79`.
- Sheets slide from the inline-end edge (right in LTR, left in RTL) — `overlay.tsx:79-82`.
- Charts are rendered LTR with a reversed X axis and right-side Y axis in RTL — `charts.tsx:32,44,51`.
- Arabic headline animation splits by words, never characters, to keep letter joining —
  `auth-layout.tsx:14,45`.

### 5.7 Proposed `AppTextStyles` roles **[R]**

Normalise the ~45 ad-hoc sizes onto the declared scale instead of reproducing them one by one. The
"scale px" column is the exact token value; rounding to whole logical pixels
(11 / 12 / 13 / 14 / 16 / 19 / 23 / 28 / 33 / 40) is a Phase 1 decision.

| Role | Scale token (px) | Weight | Height | Replaces web sizes |
|---|---|---|---|---|
| `display` | `text-4xl` (39.808) | 700 | 1.15 | Auth headline (39.8) |
| `headline` | `text-2xl` (27.648) | 700 | 1.3 | List-page H1 (26.4 on phones), auth card title (27.6) |
| `title` | `text-xl` (23.04) | 700 | 1.25 | Dashboard title (24), hero H1 (23.68), dialog title (21.6), KPI figure (20–27.5), empty-state title (20.8) |
| `sectionTitle` | `text-lg` (19.2) | 600 | 1.5 | Panel title (18.56), sheet title on phones (18.4), desk section title (18.24) |
| `subtitle` | `text-md` (16) | 700 | body | Record section heading, large button label (600), command/search input (400), auth lead (400) |
| `body` | `text-base` (14) | 400 | 1.55 | Body, inputs, table cells, menu items |
| `bodyStrong` | `text-base` (14) | 600 | 1.55 | Table name cell, kanban card title, medium button label; detail value uses 500 |
| `label` | `text-sm` (13) | 600 | 1.43 | Form label (13.6), small button, segmented (13.12), panel link (13.6, 700) |
| `bodySmall` | `text-sm` (13) | 400 | 1.43 | Page lead (13.6), panel subtitle (13.44), tooltip, error text, callout (height 1.8) |
| `caption` | `text-xs` (12) | 400 / 600 | 1.33 | Pill (600), hint (height 1.7), table header (12.8, 600), filter label (12.96, 500), KPI label (12.48, 600), chart ticks |
| `micro` | `text-2xs` (11) | 500 | 1.4 | Record code (10.72, tracking 0.05em), breadcrumb (11.36), section caption (11.2), KPI currency suffix (10.56) |
| `badge` | 9 (below the scale; keep) | 700 | 14px line | Count badge |

Add a `.tabular` variant (tabular figures) and an `.ltr` helper rather than separate numeric roles.
Whether the `system-ui` micro-labels should use the platform font or IBM Plex in Flutter is open
**[?]**.

---

## 6. Layout

### 6.1 Spacing **[V usage, I base unit]**

- Tailwind 4's default spacing unit (4px) is not overridden (`app.css:149-212`) **[I]**: `p-3` = 12,
  `p-3.5` = 14, `p-4` = 16, `p-5` = 20, `gap-2` = 8, `gap-2.5` = 10, `h-11` = 44, `h-12` = 48.
- The prototype's odd pixel values are kept as literals rather than snapped to the 4px grid: 3, 5, 7,
  9, 11, 13, 15, 17, 18, 19, 21, 22, 23, 26, 30, 35, 38px (e.g. `gap-[7px]` `button.tsx:12`;
  `p-[23px]` `overlay.tsx:50`; `gap-[13px]` `feedback.tsx:112`; `mb-[22px]` `page-header.tsx:25`).

| Pattern | Phone | Larger | Source |
|---|---|---|---|
| Page padding | 12 | 18 (sm) → 20 (lg) → 30 (xl) → 40 (≥1800) | `app-shell.tsx:71` |
| Card grid gap (KPI) | 7 | 14 (sm) | `kpi-strip.tsx:42` |
| Dashboard panel gap | 9 | 14 (sm) | `dashboard-page.tsx:98` |
| Panel padding | 13 | 20 (sm) | `dashboard-page.tsx:177-195` |
| Form grid gap | x 16, y 17 | y 20 (sm) | `record-form.tsx:280` |
| Detail grid gap / tile padding | 12 / 16 × 13 | — | `record-sheet.tsx:277-281` |
| Table row spacing | 7 | — | `record-table.tsx:72` |
| Dialog body padding | 23 | — | `overlay.tsx:50` |
| Button gap / icon size | 7 / 17 | — | `button.tsx:12` |

Flutter **[R]**: define `AppSpacing` on the 4px grid (4, 8, 12, 16, 20, 24) and keep the handful of
identity-carrying literals (7px card gap, 13px panel padding, 23px dialog padding) as named
constants rather than reproducing all seventeen.

### 6.2 Radii **[V]**

| Token | Utility | px |
|---|---|---|
| `--radius` | — | 17 |
| `--radius-sm` | `rounded-sm` | 10 |
| `--radius-md` | `rounded-md` | 17 |
| `--radius-lg` | `rounded-lg` | 22 |
| `--radius-xl` | `rounded-xl` | 28 |
| `--radius-2xl` | `rounded-2xl` | 32 |
| Tailwind default | `rounded` | 4 **[I]** |
| | `rounded-full` | pill (97 uses — the most common radius) |

Source: `app.css:84,190-195`. Comment at line 190: "17px fields, 20–22px nested cards, 28px panels,
pills elsewhere."

| Element | Radius (px) | Source |
|---|---|---|
| Buttons, inputs, selects, pills, segmented, topbar controls | pill | `button.tsx:12`; `form.tsx:11,22` |
| Inputs inside record forms | 17 | `app.css:540-545` |
| Textarea | 19 | `form.tsx:15` |
| Checkbox | 6 | `form.tsx:74` |
| Menu, popover | 20 | `overlay.tsx:143,192` |
| Menu item, command item, chart tooltip | 14 | `overlay.tsx:156`; `command-palette.tsx:88`; `charts.tsx:63` |
| Tooltip | 11 | `overlay.tsx:206` |
| Dialog | 32 | `overlay.tsx:34` |
| Sheet | 24 → 32 from sm | `overlay.tsx:105` |
| Command palette | 30 | `command-palette.tsx:53` |
| Panel | 28 (23 on phones) | `app.css:315`; `records-page.tsx:175` |
| Page heading card | 23 → 28 from md | `page-header.tsx:48` |
| Dashboard hero | 17 → 25 from sm (CSS default 30) | `dashboard-page.tsx:145`; `app.css:435` |
| KPI card | 25 | `kpi-strip.tsx:50` |
| Detail tile, kanban card, desk card | 20 | `record-sheet.tsx:279`; `kanban.tsx:158` |
| Kanban lane | 24 | `kanban.tsx:127` |
| Table row ends, callout, skeleton | 17 | `record-table.tsx:18`; `feedback.tsx:51,158` |
| Empty-state card | 26 | `feedback.tsx:112` |
| Icon chip | 16 | `app.css:404` |
| Comment bubble | 18 | `record-sheet.tsx:607` |

### 6.3 Shadows — Flutter translation

Exact CSS values are in §2.11. **[I]** A CSS `box-shadow` blur radius maps to Flutter
`BoxShadow.blurRadius` 1:1 as a starting point (the two engines derive sigma slightly differently —
compare visually). **Flutter's `BoxShadow` has no `inset`**; the web's 1px inner top highlight must
be drawn another way.

| Token | Flutter outer shadow — light | Flutter outer shadow — dark | Inner highlight (light / dark) |
|---|---|---|---|
| `shadow-1` | `BoxShadow(color: Color(0x0428333C), offset: Offset(0, 8), blurRadius: 20)` | `BoxShadow(color: Color(0x11000000), offset: Offset(0, 8), blurRadius: 20)` | 1px, `0x99FFFFFF` / `0x11FFFFFF` |
| `shadow-lift` | `BoxShadow(color: Color(0x1233434F), offset: Offset(0, 10), blurRadius: 22)` | `BoxShadow(color: Color(0x33000000), offset: Offset(0, 10), blurRadius: 22)` | none |
| `shadow-panel` | `BoxShadow(color: Color(0x04244052), offset: Offset(0, 10), blurRadius: 24)` | same as light | 1px, `0x66FFFFFF` / `0x66FFFFFF` |
| `shadow-pop` | `BoxShadow(color: Color(0x33182D42), offset: Offset(0, 28), blurRadius: 90)` | `BoxShadow(color: Color(0x4D000000), offset: Offset(0, 28), blurRadius: 90)` | 1px, `0x99FFFFFF` / `0x11FFFFFF` |
| primary button | `BoxShadow(color: Color(0x1399412A), offset: Offset(0, 5), blurRadius: 14)` | same | 1px, `0x50FFFFFF` |
| kanban card | `BoxShadow(color: Color(0x0631404C), offset: Offset(0, 7), blurRadius: 14)` | same literal (no dark variant) | 1px, `0x99FFFFFF` |

**[R]** The outer shadows are almost invisible by design (1.6% alpha in light); elevation is carried
by the rim border and the inner highlight, not by the drop shadow. In Flutter, reproduce the inner
highlight as a 1px top-edge gradient inside the border (or accept its omission) and never use
Material `elevation`, which would add a much heavier shadow than the web has. `shadow-pop` at 90px
blur is costly; a smaller blur for modal surfaces on phones is acceptable.

### 6.4 Widths and shell dimensions **[V]**

| Element | Value | Source |
|---|---|---|
| Sidebar expanded | 225px (lg), 260px (xl ≥ 1280), 280px (≥ 1800) | `app-shell.tsx:59-63` |
| Sidebar collapsed | 84px | `app-shell.tsx:59-63` |
| Sidebar below lg | hidden; opens as a start-side sheet, `max-w-[330px]`, full height, `--sheet` | `app-shell.tsx:68`; `topbar.tsx:89-96` |
| Sidebar rows | module row min-height 49, padding 15 × 10, gap 12, icon 18, chevron 12; page link min-height 32; sub-list indented 24 with a 1px guide line | `sidebar.tsx:105-140` |
| Brand mark | 52px white disc holding the 46px image; row min-height 64 | `sidebar.tsx:16-18` |
| Topbar | min-height 55 (below lg) / 78 (lg+), 15px gap below, radius 14 / 20, `shadow-1`, **not sticky** | `topbar.tsx:81-87` |
| Topbar controls | 42px discs, icons 19px | `topbar.tsx:20-21` |
| Topbar search trigger | 42 high; 38 wide icon-only on phones; min 125 (sm) / 180 (xl); radius 40; 1.5px rim | `topbar.tsx:121` |
| Content | **no max width** (`w-full flex-1`) | `app-shell.tsx:73` |
| Dialog | `calc(100vw - 2rem)`, max 512 **[I]**, max-height `min(88dvh, 760px)` | `overlay.tsx:34` |
| Sheet (record drawer) | max 650; floats 6px from the edges (14px from sm) | `overlay.tsx:64,105-106` |
| Command palette | top 12vh; max 576 **[I]**; list max-height `min(60vh, 460px)` | `command-palette.tsx:53,73` |
| Auth | two columns from lg; brand panel hidden below lg; form card max 448 **[I]**, padding 24 / 32 | `auth-layout.tsx:21-22,70` |
| Table | min-width 720 inside a horizontal scroller | `record-table.tsx:71-72` |
| Kanban lane | 288 wide, min-height 230 | `kanban.tsx:127` |
| Body | `min-width: 320px` | `app.css:226` |

### 6.5 Breakpoints

Tailwind defaults, not overridden **[I]**: `sm` 640, `md` 768, `lg` 1024, `xl` 1280, `2xl` 1536.
Usage **[V]**: `sm:` 157, `lg:` 52, `md:` 47, `xl:` 24, `2xl:` 4; custom `min-[1800px]` 4,
`min-[1500px]` 4, `max-[360px]` 2, `min-[371px]` 1. CSS: `@media (max-width: 660px)` shrinks the hero
art (`app.css:489-507`). JS: phone = `(max-width: 639px)` moves toasts to top-centre
(`main.tsx:58-68,84`).

Grid patterns **[V]**: KPI strip 2 columns → 4 from lg (`kpi-strip.tsx:42`); dashboard panels 1 → 2
from lg (`dashboard-page.tsx:98`); record form and detail 1 → 2 from sm, wide fields span 2
(`record-form.tsx:280,349`); shortcuts 1 → 2 (≥ 371px) → 4 (≥ 1800) (`home-desk.tsx:67`).

### 6.6 z-layers **[V]**

There is no layered scale: everything floating is `z-50` (dialog and sheet scrim + content, menus,
popovers, tooltips, command palette — `overlay.tsx:15,34,88,105,143,192,206`). Others: `z-[500]` once
(map overlay), `z-[2]` sticky form footer (`record-form.tsx:368`), `z-[1]` content above decorative
layers, `z-0` sidebar marker, `-z-10` assistant dots. Flutter gets this ordering from `Navigator` /
`Overlay`; no z-index table is needed **[R]**.

### 6.7 What this means on a phone **[R]**

The web is already responsive below 640px, so the phone values above are the reference — they are
not new designs.

| Topic | Recommendation |
|---|---|
| Page padding | 12 logical px (the web's phone value). |
| Radii | Use the phone variants: panel 23, page heading 23, hero 17, sheet 24, topbar 14. Keep pills. |
| Columns | KPI grid 2 columns with a 7px gap; forms and detail tiles single column below 640. |
| Navigation | The web hides the sidebar below 1024px and opens it as a start-side sheet (max 330px). Whether Flutter keeps a drawer or adds a bottom bar is a navigation decision for `FLUTTER_ARCHITECTURE.md`; visually, the active item is `--ember` icon / bold `--ember-strong` label on a `.raised` row. |
| Topbar | 55px minimum height, 42px round controls, not sticky on the web. A pinned Flutter app bar is a platform choice — keep the control size and glass treatment. |
| Touch targets | Web heights are 38 / 42 / 48 (buttons), 44 / 46 (inputs), 42 (topbar discs), 36 (`icon-sm`). Keep the visual sizes; pad the hit area to at least 48 logical px where the visual is smaller. |
| Tables | The web forces `min-width: 720px` with horizontal scroll. On a phone render records as a card list (§7.5). |
| Overlays | Dialog width is `100vw − 32px`; the sheet floats 6px from the edges with a 24px radius; toasts go to top-centre on phones. |
| Safe areas | The web sets `viewport-fit=cover` (`app.blade.php:5`) but uses no `env(safe-area-inset-*)` padding (grep of `resources/`: none) **[V]**. Use `SafeArea` in Flutter. |
| Hover states | `--hover` fills and hover lifts have no phone equivalent; reuse `--hover` as the pressed/ink highlight colour. |

---

## 7. Components

The web UI kit is five hand-written files on Radix primitives + `class-variance-authority`:
`button.tsx`, `feedback.tsx`, `form.tsx`, `overlay.tsx`, `segmented.tsx` under
`resources/js/components/ui/` **[V]**. There is no stock shadcn `card.tsx`, `tabs.tsx` or `badge.tsx`
even though `components.json` declares shadcn `new-york` / `slate`.

### 7.1 Buttons — `resources/js/components/ui/button.tsx` **[V]**

Base (line 12): pill, `font-weight: 600`, gap 7px, icon 17px, no wrap; transition of
background / border / colour / shadow / transform over **180ms**; pressed `translateY(1px)`;
disabled `opacity 0.42`, no shadow, no pointer events. Defaults: `variant: 'secondary', size: 'md'`
(line 33).

| Variant | Look | Source |
|---|---|---|
| `primary` | 1px border #CA8067; gradient 145° #B65B43 → #913C29; white label; shadow per §2.2; hover flat #963E2A. Dark: label #152C39 on #FFC0A9 → #EF9274, hover #F6A58A | `app.css:341-356` |
| `secondary` | label `--ink`; `--field-glass`; 1.5px `--rim`; `inset 0 1px #fff4`; hover `--hover` | `app.css:358-366` |
| `ghost` | transparent border, label `--ink`, hover `--hover` | `button.tsx:19` |
| `danger` | label `--bad`; `--field-glass`; 1px border #BD5944 18%; hover `--hover` | `app.css:368-375` |
| `navy` | **renders identically to `primary`** (comment line 21: "The prototype has no navy buttons") | `button.tsx:21-22` |
| `link` | no border or padding, bold, `--harbor`, underline on hover (offset 4px) | `button.tsx:23` |

| Size | Height | H-padding | Font |
|---|---|---|---|
| `sm` | 38 | 14 | 13px |
| `md` | 42 | 16 | 14px |
| `lg` | 48 | 24 | 16px |
| `icon` | 42 × 42 | — | — |
| `icon-sm` | 36 × 36 | — | — |

States: loading prepends a spinning `LoaderCircle`, sets `disabled` and `aria-busy` (lines 51-52);
focus is the global 2px `--ring` outline with 3px offset; `IconButton` defaults to `ghost` / `icon`
and requires a label used as `aria-label` and `title` (lines 59-61).

**Flutter [R]:** one `AppButton` with the same six variants (alias `navy` to `primary`) and five
sizes; `StadiumBorder`; primary as a `DecoratedBox` with the gradient, switching to the flat
"hover" colour while pressed; `Semantics(label:)` and a `Tooltip` for icon buttons; loading replaces
the leading icon with a 17px spinner and disables the button.

### 7.2 Inputs — `resources/js/components/ui/form.tsx` **[V]**

| Control | Values | Source |
|---|---|---|
| Shared | `.field` look (field-glass, 1.5px rim, inset highlight), `px-4`, 14px; placeholder `muted` 80%; disabled 60% opacity; invalid `border --bad` | lines 7-8 |
| Text input | height 44, pill. Inside record forms: radius 17, min-height 46 | 10-12; `app.css:540-545` |
| Textarea | min-height 96 (115 in record forms), radius 19, `py-2.5`, line-height 1.75, vertical resize | 14-16; `app.css:547-549` |
| Field wrapper | column, gap 6; label 13.6px semibold; required `*` in `--ember-strong`; error 13px `--bad` with `role="alert"`; hint 12px / 1.7 muted | 30-68 |
| Checkbox | 20 × 20, radius 6, `.field` look; checked → border and fill `--ember-strong`, 14px `Check` at stroke 3 in `--on-accent`; focus ring 3px `ember` 30%; disabled 50% | 70-84 |
| Switch | 44 × 24 pill, 1px rim, off `--line-strong` → on `--ember-strong`, 2px padding; 18px white thumb with `shadow-1`, travels 20px (mirrored in RTL), thumb becomes `--on-accent` when checked in dark | 86-98 |
| Password | eye toggle inside the field at the end, 16px icon, field forced LTR | `login-page.tsx:50-61` |
| Date input | LTR text field (`DD/MM/YYYY`, tabular) + 32px round calendar button (`CalendarDays` 16px); error 12.8px `--bad` | `date-input.tsx:72-119` |
| Attachment row | min-height 46, radius 17, 1.5px **dashed** `--line-strong`, `--surface-2` | `inputs.tsx:177` |

States: focus = global terracotta outline; invalid = `--bad` border; disabled = 60% opacity.

**Flutter [R]:** a single `InputDecorationTheme` (filled with the field-glass gradient or its solid
fallback from §8, `OutlineInputBorder` 1.5px `glassBorder`, pill for toolbar/auth fields and 17px
radius inside record forms, 44/46 height, 16px horizontal padding), focused border 2px `focusRing`,
error border `danger`. Custom `AppCheckbox` / `AppSwitch` to keep the 20px / 44×24 geometry — the
Material defaults differ in size and colour. Date entry → the platform date picker themed with the
palette, displayed as `DD/MM/YYYY`.

### 7.3 Selects and dropdowns **[V]**

| Control | Values | Source |
|---|---|---|
| Select | **native `<select>`**, height 44, pill, `ps-3 pe-9`, 16px `ChevronDown` muted at the end; options themed `--sheet` / `--ink`; optgroups `--sheet` / `--muted` / 700 | `form.tsx:18-27`; `app.css:280-291` |
| RefSelect (searchable combobox) | trigger `.field` 44 high pill `ps-4 pe-12`; clear `X` 14px; `ChevronsUpDown` 16px; popover = trigger width, min 256; search input 40 high pill; list max-height 256, padding 6; option radius 14, `px-3 py-2`, selected row `ink` 6%, chosen option shows `Check` in `--ember` | `resources/js/components/records/inputs.tsx:65-131` |
| StatusSelect (inline status) | native select, pill, 1px `--line`, `--surface`, semibold; compact 32 high / 12.8px, regular 40 high / 14.08px; focus 2px ember ring; disabled 60% | `resources/js/components/records/status-select.tsx:55-58` |
| Dropdown menu | min-width 192, radius 20, 1.5px rim, `--sheet`, padding 6, `shadow-pop`, offset 8, aligned end; item gap 10, radius 14, `px-3 py-2`, 14px, highlight `ink` 6%, icons 16px muted, `danger` → `--bad`; separator 1px `--line`; radio item indicator = 8px `--ember` dot, checked semibold `--ember-strong` | `overlay.tsx:133-180` |
| Popover | radius 20, 1.5px rim, `--sheet`, padding 16, `shadow-pop`, offset 8, aligned start | `overlay.tsx:184-197` |

**Flutter [R]:** native selects → a modal bottom sheet list with the same option row styling
(radius 14, check mark in `accent`); RefSelect → the same bottom sheet with a search field on top,
backed by the API; StatusSelect → a tappable status pill opening that sheet; dropdown menus →
`showMenu` / `MenuAnchor` themed to radius 20, `surface`, 1.5px `glassBorder`, or a bottom sheet
when the list is long.

### 7.4 Cards and surfaces **[V]**

There is no Card component; surfaces are the CSS classes in §2.10. Usage in TSX: `.panel` 63,
`.field` 45 (also used as a tile), `.glass` 19, `.raised` 7, `.icon-chip` 5, `.sheet-glass` 3.

| Card | Values | Source |
|---|---|---|
| Panel (section card) | `.panel`, radius 23 → 28 (md), padding 13 → 20 (sm); header row with bottom hairline (`pb-15 mb-17`), title 18.56px semibold, optional subtitle, optional terracotta "view all" link | `dashboard-page.tsx:177-195` |
| KPI card | `.glass`, radius 25, padding 12 → 17; icon disc 28 / 35 (`--surface-2`, toned icon 16 / 20) + 16px muted arrow; label; figure; hover lift 2px + `--ember` border + `shadow-lift`, 180ms | `kpi-strip.tsx:46-69` |
| Detail tile (label / value) | `.field`, radius 20, padding 16 × 13 | `record-sheet.tsx:279-281` |
| Shortcut tile | `.raised`, radius 18 → 22 (md), padding 12 → 20, min-height 76 → 94, icon chip 34 / 46 | `home-desk.tsx:90-97` |
| Desk card | radius 20, 1px rim, `--glass`, padding 14 × 9, icon chip 46 | `home-desk.tsx:180-185` |
| Page heading card | `.page-heading` (1.5px rim, inner-glass, coral radial glow on the end side), padding 18, radius 23 → 28, breadcrumb above, 22px bottom margin | `page-header.tsx:26-48`; `app.css:410-427` |
| Dashboard hero | `.hero`, min-height 180 → 238 (sm), text padding 11 × 14 → 35 × 30; decorative art (cube, orbits, orbs) | `dashboard-page.tsx:142-173` |
| Icon chip | 46 × 46, radius 16, `--surface-2`, icon `--ember-strong` | `app.css:398-407` |
| Related-records group | radius 20, 1.5px rim, `--surface-2`; header button min-height 46; title semibold `--ember-strong`; count chip; chevron rotates 180° | `record-sheet.tsx:556-563` |
| Activity timeline | start border `--line-strong`, 8px `--ember` dots | `record-sheet.tsx:373-376` |

**Flutter [R]:** three decoration presets — `AppSurface.panel`, `.glass`, `.field` (plus `.raised`)
— implemented as `DecoratedBox` + optional `BackdropFilter` per §8, not Material `Card`. Related
groups → `ExpansionTile` styled to match. The hero art is decorative and can be simplified to the
gradient and the cube icon on phones (the web already shrinks it below 660px).

### 7.5 Tables — `resources/js/components/records/record-table.tsx` **[V]**

- Rows are **separate glass strips 7px apart**, not a ruled grid: `border-separate`,
  `border-spacing-y-[7px]`, table `min-width: 720px` in a horizontal scroller (lines 71-72).
- Header: 12.8px semibold muted, cell `px-3 py-[7px]`, bottom border #8796A3 14.5%
  (`0x258796A3`); sortable with ArrowUp / ArrowDown (active, `--ember-strong`) or ArrowUpDown at 14px
  (49-59). First column 34% wide (75).
- Cell: `--surface-2`, top/bottom border white 32.2% (`0x52FFFFFF`; dark uses `--rim`), `px-3 py-3.5`,
  row hover `--hover` 150ms; first and last cell rounded 17px on the outer side (17-18).
- Name cell: optional 36px avatar for people types, record code above the name, name semibold
  (→ `--ember-strong` on hover); other cells max-width 224, truncated, `--ink-2`; status column is a
  StatusPill or an inline StatusSelect when editable (91-120).
- Loading: 6 skeleton rows when empty; existing rows dim to 60% while refetching (80-88).
- Pagination: top hairline, `px-5 py-[15px]`, "from–to of total" + Previous / `page / last` / Next
  (small buttons), **15 rows per page** (126-141; `records-page.tsx:101`).
- Line-items table inside a record: `.field` radius 20, cells `px-3 py-2`, header 13px muted medium,
  hairline dividers, footer `--surface-2`, numbers end-aligned tabular (`record-sheet.tsx:418-451`).

**Flutter [R]:** **table → card list.** Each record is one glass strip (`surfaceSoft`, radius 17,
14px vertical padding) showing: record code (micro) above the name (bodyStrong), status pill at the
end, and 2–3 secondary fields in `textSecondary` below. Sorting moves into a sort menu in the toolbar;
pagination becomes infinite scroll or "load more" using the web's page size of 15; pull-to-refresh
replaces the dimmed refetch state. Line-items tables stay tabular inside a horizontal scroller, or
become stacked rows when there are more than three columns.

### 7.6 Filters and toolbar — `resources/js/components/records/records-page.tsx` **[V]**

Toolbar at the top of the list panel (175-176): wrapping row, gap 5 → 10 (md), padding 13 → 19,
bottom hairline, background `linear-gradient(160deg, --surface-2, transparent)`. In order: search
input (full width on phones); Status select (width 144, visible muted label 12.96px); Priority select
(128); Project RefSelect (192); date-range button (secondary + `CalendarRange`; active state border
`ember` 50% + `--ember-strong` text; opens a 288px popover with two date inputs, ghost "Clear",
primary "Apply"); Table / Board segmented pushed to the end (183-228, 253-298). Header actions:
primary "Add" (`Plus`), secondary "Export CSV" (`Download`) (157-172).

**Flutter [R]:** search field stays visible at the top of the list; the selects and the date range
collapse into a single "Filters" button (with a count badge when any are active) that opens a modal
bottom sheet with the same controls and Clear / Apply buttons; active filters can be echoed as
dismissible pills under the search field. "Add" → primary button in the app bar or a floating action
button using the primary gradient. Export CSV → overflow menu (availability on mobile is a scope
question, not a design one).

### 7.7 Search **[V]**

- List search: `Input type="search"`, 17px `Search` icon at the start, `ps-10`, debounce 280ms —
  `records-page.tsx:63,177-181`.
- Global search trigger in the topbar: 42px high pill, icon-only on phones — `topbar.tsx:121`; opens
  the command palette (§7.17).

**Flutter [R]:** the same pill field with a leading 17px search icon and a clear button; keep the
280ms debounce. Global search opens a full-screen search route (§7.17).

### 7.8 Dialogs — `overlay.tsx:14-54` **[V]**

Scrim: `--backdrop` + 8px blur, fades. Dialog: `.sheet-glass`, centred, radius 32, width
`100vw − 32px` up to 512, max-height `min(88dvh, 760px)`; header with bottom hairline on `--sheet`,
padding 24 × 18, title 21.6px bold, optional description 13px muted; body padding 23, scrollable;
close button = `.field` 42px circle with a 20px `X`. Enter: fade + slide up 6px **[I]**; exit: fade.

**Flutter [R]:** `showDialog` with a custom `Dialog` (radius 32, 1.5px `glassBorder`, the sheet
gradient, `shadow-pop`), `barrierColor: scrim`. Confirmations stay as centred dialogs; anything with
a form longer than a few fields becomes a bottom sheet or a route (§7.9). The 8px scrim blur can be
dropped on Android (§8).

### 7.9 Sheets and drawers — `overlay.tsx:58-129` **[V]**

The record drawer is a floating glass card on the inline-end edge: max-width 650, inset 6px (14px
from sm), radius 24 → 32, header padding 18 × 17 → 24 × 21 with title, description, optional actions
and close; body scrolls; slides in 300ms / out 200ms. A `bare` variant is an edge-to-edge
full-height panel with `shadow-pop` and no chrome — used for the mobile navigation sheet. All overlay
content carries `data-lenis-prevent`.

**Flutter [R]:** on a phone a 650px side drawer is the whole screen, so: **record detail / record
form → a full-screen route** (app bar = sheet header: title, actions, back) with the web's slide
direction left to the platform page transition; **short pickers, filters, quick-create → modal
bottom sheets** (top radius 24, drag handle, `surface` fill). Navigation sheet → `Drawer` on the
start side, max width 330.

### 7.10 Tabs and segmented controls **[V]**

There is no Radix Tabs. Three different tab-like controls exist:

| Control | Values | Source |
|---|---|---|
| `Segmented` (main one) | row of separate pills, gap 6, wraps; each pill 1px border, `px-13`, 13.12px, height 42 (`md`) / 38 (`sm`), icons 16; inactive border #797F81 12.2% (`0x1F797F81`), text `--ink-2`; active transparent border, semibold `--ink`, over a sliding pill (1px rim, `--sheet`, shadow `0 5px 14px #49494908`) animated as a shared layout spring (bounce 0.18, 0.45s); uses `aria-pressed`; the `tone` prop is ignored | `segmented.tsx:27-58` |
| Account option group | boxed: radius 17, 1px `--line`, `--surface-2`, padding 2; option radius 7, `px-3.5 py-1.5`, 13px; active `--surface`, medium, `shadow-1` | `resources/js/features/account/account-page.tsx:293-303` |
| Calendar view switch | height 28, radius 4 **[I]**, `px-3`, 13px; active `--navy` ground with `--navy-ink` text | `resources/js/features/workspace/calendar-page.tsx:225-226` |

**Flutter [R]:** standardise on the `Segmented` look — one `AppSegmented` widget (pills, sliding
`surface` indicator via `AnimatedPositioned` / `AnimatedAlign`, ~450ms with a light overshoot).
Use it wherever the web uses any of the three. If a screen needs swipeable tabs, style `TabBar` to
the same pills rather than the Material underline.

### 7.11 Badges **[V]**

| Badge | Values | Source |
|---|---|---|
| Count badge | min-width 16 pill, 1px rim, `--ember-strong` fill, `--on-accent` text, 9px / 14px bold system-ui, hidden at 0, caps at `99+`, positioned top-end of topbar controls | `feedback.tsx:35-48`; `topbar.tsx:147,151` |
| Count chip (lane counter) | pill, 1px rim, `--surface-2`, `px-7 py-1px`, 13px muted tabular | `kanban.tsx:103`; `record-sheet.tsx:562` |
| Record code | `.record-code` — 10.72px / 500, tracking 0.05em, muted, LTR-isolated | `display.tsx:29-31`; `app.css:296-302` |
| Record link | bold `--ember-strong` text button, underline on hover; plain semibold when not openable; deleted references muted + strikethrough | `display.tsx:34-54,74` |

**Flutter [R]:** `Badge` widget themed to `accentStrong` / `onAccent` with the `99+` cap; the count
chip and record code as small text widgets using the `micro` / `bodySmall` styles.

### 7.12 Status pills **[V]**

`Pill` (`feedback.tsx:20-33`): inline pill, gap 5, `px-2.5 py-1`, 12px semibold, border #83939B
14.5%, background `--field-glass`, **leading 5px dot in the text colour**, label truncates. Tone sets
only the text and dot colour (§2.7) — "Colour is never the only signal" (comment line 19).
`StatusPill` (`display.tsx:12-21`) resolves tone from `toneFor(entity.status, index)` and shows the
translated stage label, or `—`. `StagePill` (23-27) does the same for `priority` / `health`; other
enums render as plain text (79-84).

**Flutter [R]:** one `StatusPill(tone, label)` widget using the tone table in §2.7 and the stage
table in §4. Keep the neutral glass background and the dot — do not switch to filled coloured chips,
which is the most common way this identity gets lost in a port.

### 7.13 Avatars — `feedback.tsx:59-75` **[V]**

Initials only (no photos): circle, 1px rim, field-glass background, bold initials (first letters of
the first two words, upper-cased — `utils.ts:14-22`), tone by name hash from
`harbor / ok / violet / warn`. Sizes: `sm` 28px / 11px text; `md` 36 / 12; `lg` 44 / 16. Fallback
glyph `·`. `aria-hidden`.

**Flutter [R]:** a small `AppAvatar` widget (not `CircleAvatar`'s default colours) with the same
three sizes; the hash must give the same tone as the web for the same name — port `toneOf`
(`utils.ts:25-29`) exactly in Phase 1.

### 7.14 Tooltips — `overlay.tsx:199-212` **[V]**

Delay 350ms, offset 6, default side bottom; radius 11, `--navy` ground, `px-3 py-1.5`, 13px
`--navy-ink`, `shadow-lift`, fade in. The navy ground flips to light in dark mode.

**Flutter [R]:** tooltips are a hover affordance — **none by default on phones.** Keep a themed
`Tooltip` (long-press) only on icon-only buttons, styled `inverseSurface` / `onInverseSurface`,
radius 11; make sure every such button also has a semantic label.

### 7.15 Toasts — `resources/js/main.tsx:80-88` **[V]**

`sonner` `<Toaster>` with `closeButton`, `richColors`, `font-sans`; position top-centre on phones,
otherwise on the start side (`bottom-right` in Arabic, `bottom-left` in English) so it never covers
a drawer's Save button. No `theme` prop and no CSS overrides → **toast colours are sonner's own, not
Findo tokens** **[I]**. Calls: `toast.success` ×44, `toast.error` ×36, `toast.warning` ×2,
`toast.info` ×1, `toast.message` ×1.

**Flutter [R]:** a floating `SnackBar` (or a top banner, matching the web's phone position) built
from tokens: `surface` fill, 1.5px `glassBorder`, radius 17, a leading icon in `success` / `danger`
/ `warning` / `accentStrong`. Since the web toast colours are not part of the identity, there is
nothing to preserve here beyond position and wording.

### 7.16 Empty, loading and error states — `feedback.tsx` **[V]**

| State | Values | Lines |
|---|---|---|
| EmptyState (full) | min-height 260, centred column gap 13, radius 26, padding 22 × 38; 1.5px rim + inner-glass (`bare` drops both); `.empty-orb` 66px holding a 28px icon (default `FileText`); title 20.8px bold; body 14.4px / 1.8 muted, max 49ch; optional action | 109-124 |
| EmptyState (compact) | min-height 145, 28px muted icon, semibold title, optional 13px body | 99-108 |
| ErrorState | `role="alert"`, column gap 12, padding 24 × 48, `TriangleAlert` 24px `--bad`, message 14px `--ink-2`, Retry = small secondary button with `RefreshCw` | 127-141 |
| Callout | radius 17, 1px `--line` + 3px start rule in the tone colour, `--surface-2`, `px-4 py-3`, 13.6px / 1.8; `bad` = full border #C26855 33.3%, bg #D47860 6.3%, text `--bad` | 144-167 |
| Skeleton | `animate-pulse`, radius 17, `--surface-3`. Shapes: table rows 20 high; KPI 118 high radius 25; panels 288 / 224 radius 28; kanban 288 × 288 radius 24 ×4 | 50-52; `dashboard-page.tsx:299-313`; `kanban.tsx:83-90` |
| Spinner | `LoaderCircle` 20px, spinning, muted; full-page = centred 24px spinner | 54-56; `app-shell.tsx:15-21` |

**Flutter [R]:** three shared widgets — `EmptyState`, `ErrorState(onRetry)`, `AppSkeleton` — with
the same geometry. Skeletons pulse opacity only (no shimmer sweep — the web does not have one).
Use the Lucide `LoaderCircle` glyph rotating, or a `CircularProgressIndicator` tinted `textMuted` at
20px.

### 7.17 Command palette — `resources/js/components/layout/command-palette.tsx` **[V]**

Opened by Ctrl/Cmd+K (`app-shell.tsx:35-44`) or the topbar search pill. `.sheet-glass`, radius 30,
top 12vh, max width 576, enters with fade + slide down 8px. Header: pill `.field` with `Search` 17px
+ input 48 high / 16px + 16px spinner while fetching (60-71). List padding 10; group headings 12px
muted ("Record", "Open"). Record item: `FileText` 16px, name medium, type + record code 13px muted,
StatusPill at the end (81-98). Page item: module icon 16px, "Module / Page" (108-121). Selected row
`ink` 6%, radius 14. Empty: centred 14px muted. Debounce 220ms, minimum 2 characters; 12 pages by
default, 8 when filtering (26, 31, 40).

**Flutter [R]:** **command palette → a full-screen search route** opened from the app bar search
icon: autofocused pill field at the top, the same two result groups (records, pages), the same row
content and the same 220ms debounce and 2-character minimum. Keyboard shortcut and the "selected
row" highlight do not apply on touch.

### 7.18 Kanban (for completeness) — `resources/js/components/records/kanban.tsx` **[V]**

Board: horizontal scroll, gap 14, padding 18. Lane: 288 wide, min-height 230, radius 24, 1.5px rim,
inner-glass, padding 13; header = 8px tone dot + title + count chip. Card: `.field` radius 20,
padding 14, title terracotta 2-line clamp, grip handle, record code, amount, due date (`--bad` when
overdue), owner avatar `sm`. Drag feedback: allowed lanes dashed `ember` 50% + `ember-soft` 40%;
hovered lane solid `--ember`; disallowed lanes 45% opacity; dragged source 30% opacity; overlay
clone rotated 1.5° on `--sheet` with `shadow-pop`; drag starts after 6px.

**Flutter [R]:** horizontally paged lanes (one lane ≈ one screen width, 288px is close to a phone
width already); changing status by drag is optional on phones — the StatusSelect bottom sheet covers
the same action. Scope belongs to the feature plan.

---

## 8. Glass / blur treatment

### 8.1 Exact CSS **[V]**

```css
/* resources/css/app.css:305-334, 528-533 */
.glass       { background: var(--glass); border: 1px solid var(--rim); box-shadow: var(--shadow-1);
               backdrop-filter: blur(20px) saturate(1.17); }
.panel       { border: 1.5px solid var(--rim); border-radius: 28px; background: var(--inner-glass);
               box-shadow: var(--shadow-panel); backdrop-filter: blur(18px); }
.raised      { background: var(--raised-glass); border: 1px solid var(--rim); box-shadow: var(--shadow-1); }
.field       { background: var(--field-glass); border: 1.5px solid var(--rim);
               box-shadow: inset 0 1px 1px #fff4; color: var(--ink); }
.sheet-glass { border: 1.5px solid var(--rim); background: linear-gradient(145deg, var(--sheet), var(--canvas));
               box-shadow: var(--shadow-pop); backdrop-filter: blur(32px); }
/* Modal scrim — Tailwind classes at resources/js/components/ui/overlay.tsx:14-15:
   fixed inset-0 z-50 bg-[var(--backdrop)] backdrop-blur-[8px] */
```

Four blur radii are in use: 8px (scrim), 18px (panel), 20px (glass, hero), 32px (sheet-glass).
`.raised` and `.field` are translucent but **not** blurred. `.sheet-glass` has a blur declared on an
opaque gradient, so the blur contributes nothing visible **[I]**.

### 8.2 Flutter translation

- **[I]** A CSS `blur(Npx)` length is the Gaussian standard deviation, so `blur(20px)` ≈
  `ImageFilter.blur(sigmaX: 20, sigmaY: 20)`.
- `saturate(1.17)` has no cheap `BackdropFilter` equivalent. **[R]** Drop it.
- The translucent tokens only look right over the page gradient. Wherever a blur is removed, the
  token must be replaced by a solid colour, not left translucent over arbitrary content.

### 8.3 Performance recommendation **[R]**

`BackdropFilter` forces an offscreen layer and a blur pass per widget on every frame that the
content behind it changes. A screen of 15 blurred list rows plus blurred panels — which is what a 1:1
port of the web would be — will drop frames on low-end Android devices.

| Surface | Flutter treatment |
|---|---|
| Page background | Paint the `--page-bg` gradient once (a `CustomPainter` or stacked `RadialGradient`s inside a `RepaintBoundary`). It is fixed on the web, so it does not scroll. |
| App bar / bottom bar | **Real `BackdropFilter`** (sigma 20), clipped with `ClipRRect`. One or two per screen is affordable. |
| Auth screen card | **Real `BackdropFilter`** (sigma 18) — a single static card over a static background. |
| Modal scrim | Scrim colour only; the 8px blur is optional and should be off on Android by default. |
| Panels, KPI cards, list rows, fields, pills, tiles | **No `BackdropFilter`.** Use the solid fallback below. Because the background behind them is a slow gradient with no detail, the blur is visually almost indistinguishable from a flat translucent fill there. |
| Dialogs, sheets, menus, popovers | Already opaque on the web (`--sheet`, sheet gradient). No blur. |

Provide a `glassEnabled` switch (default on for iOS and capable Android, off below a chosen device
tier and when the OS "reduce transparency" setting is on) so the decision can be tuned without
touching widgets.

### 8.4 Solid-colour fallback tokens **[R]**

Two options per surface. Option A reuses an existing opaque web token. Option B is **derived** — the
translucent token alpha-composited over `--paper` — and is therefore not a value found in source;
the real page has a gradient behind and surfaces stack, so treat B as an approximation to tune by
eye.

| Glass surface | Option A (existing token) | Option B light (derived) | Option B dark (derived) |
|---|---|---|---|
| `--glass` | `--sheet` #FAF9F8 / #213741 | #ECECEB | #1A303B |
| `--surface-2` | `--sheet` | #EFEEEE | #1E303A |
| `--surface-3` | — | #DBDCDC | #263740 |
| `--hover` | `--sheet` | #F5F5F5 | #263740 |
| `--rim` (border) | — | #F8F8F7 | #384C55 |
| `--line` | — | #DADBDC | #2B3F48 |
| `--line-strong` | — | #CCCFD2 | #445962 |
| `--field-glass` (145°) | `--sheet` | #F9F8F8 → #F1F0F0 | #24353F → #1B2D37 |
| `--inner-glass` (145°) | `--sheet` | #F3F2F2 → #EBEAEA (60%) → #DEE1E2 | #1F313B → #192B35 (60%) → #1D2B34 |
| `--ember-soft` | — | #E7D8D4 | #34363B |
| `--harbor-soft` | — | #E0D5D2 | #31393F |
| `--ok-soft` | — | #D2DBD8 | #1F3E42 |
| `--warn-soft` | — | #DDD8D0 | #313B3B |
| `--bad-soft` | — | #E0D6D5 | #313840 |
| `--violet-soft` | — | #DAD7DE | #2B394B |

Recommended default: keep the translucent tokens for fills that sit directly on the page gradient
(they need no blur to look right there), and use Option B only where a surface is drawn over
scrolling content.

---

## 9. Motion

### 9.1 Libraries and constants **[V]**

`gsap ^3.13.0` (+ `Flip`, `SplitText`), `lenis ^1.3.4`, `motion ^12.18.1`, `tw-animate-css ^1.3.4` —
`package.json`; `resources/js/lib/motion.ts:1-7`. GSAP defaults: `ease: 'power3.out', duration: 0.45`
(line 8). Shared constants (13-20): `fast 0.18`, `base 0.32`, `slow 0.6`, `enter 'power3.out'`,
`exit 'power2.in'`, `spring 'back.out(1.4)'` — only `base` and `enter` are referenced. There are no
custom `@keyframes` in `app.css`.

Flutter curve equivalents **[I]** (GSAP `power2` is the cubic family, `power3` the quartic):
`power3.out` ≈ `Curves.easeOutQuart`; `power2.out` ≈ `Curves.easeOutCubic`;
`power2.in` ≈ `Curves.easeInCubic`; `power3.inOut` ≈ `Curves.easeInOutQuart`. Confirm by eye in
Phase 1.

### 9.2 Animation inventory and decisions

Animation values **[V]**; the Decision and Flutter columns are **[R]**.

| Animation | Duration / easing | Where | Decision | Flutter equivalent |
|---|---|---|---|---|
| Page change settle | fade + rise 6px, 0.32s, `power2.out` | `app-shell.tsx:47-53` | Replace with native | Platform page transition (`PageTransitionsTheme`); do not stack a second fade on top |
| Sidebar active-page marker | pill glides to the active link, 0.45s `power3.inOut`; hide fade 0.15s | `sidebar.tsx:58-79` | Simplify | `AnimatedPositioned` / `AnimatedContainer` on the drawer or nav selection, ~300ms |
| Sidebar sub-menu expand | grid rows 0fr ↔ 1fr, 300ms ease-out; chevron 180° in 200ms | `sidebar.tsx:127,129` | Preserve | `ExpansionTile` / `AnimatedSize` 300ms + `AnimatedRotation` 200ms |
| KPI cards entrance | rise 12px + fade, 0.5s, stagger 0.05s, `power3.out` | `kpi-strip.tsx:33-39` | Simplify | One fade for the strip, or staggered `AnimatedOpacity` / `AnimatedSlide`; first load only |
| KPI number count-up | 0 → value in 1.1s, easeOut = cubic-bezier(0.33, 1, 0.68, 1) | `kpi-strip.tsx:60-66`; `CountUp.tsx:92,187,195` | Preserve | `TweenAnimationBuilder<double>` 1100ms, `Cubic(0.33, 1, 0.68, 1)`, formatted with the locale number formatter and tabular figures |
| KPI / tile hover lift | −2px, `--ember` border, `shadow-lift`, 180ms | `kpi-strip.tsx:50`; `home-desk.tsx:90` | Drop | No hover on touch; use the pressed highlight |
| Segmented pill | shared-layout spring, bounce 0.18, 0.45s | `segmented.tsx:52-56` | Preserve | `AnimatedAlign` / `AnimatedPositioned` 450ms with a light overshoot (`Curves.easeOutBack`, tuned) |
| Kanban card move | GSAP Flip, 0.4s `power3.out`, after an optimistic status change | `kanban.tsx:50-54,70` | Simplify | Implicit animations: `AnimatedList` insert/remove or `AnimatedSwitcher`, 400ms |
| Kanban lane feedback | colour / border / opacity, 150ms **[I]** | `kanban.tsx:127` | Preserve | `AnimatedContainer` 150ms |
| Org chart reveal | fade + rise 8px, 0.32s, stagger 0.04s | `org-chart-page.tsx:91-102` | Simplify | Single fade-in |
| Calendar period slide | fade from 0.4 + slide ±16px, 0.32s `power3.out`; sign flips in RTL | `calendar-page.tsx:157-167` | Preserve | `AnimatedSwitcher` with a directional `SlideTransition` (respect `Directionality`) or `PageView` |
| Sign-in headline (SplitText) | split by words, rise 40px + fade, 0.9s, 70ms stagger, `power3.out` | `auth-layout.tsx:41-52` | Drop or simplify | Simple fade-in of the whole headline. Note the web hides this panel below 1024px, so phones never see it today |
| Sign-in background (Threads, WebGL2) | continuous; colours #ED795F / #F4A787, 70 lines, speed 0.35, angle −18°, wrapper opacity 80% | `auth-layout.tsx:24-36`; `Threads.tsx:218-238` | Replace | Static `--page-bg` gradient, or a lightweight `CustomPainter` of a few sine lines in the two coral colours. **Auth screen only**; paused under reduced motion |
| Smooth scroll (Lenis) | `lerp 0.14`, `smoothWheel`, `syncTouch: false` | `lenis.tsx:29-44` | **Drop** | Native scroll physics (`BouncingScrollPhysics` on iOS, `ClampingScrollPhysics` on Android). Lenis already leaves touch scrolling native |
| Dialog | fade + slide up 6px in; fade out (150ms **[I]**) | `overlay.tsx:35` | Replace with native | `showDialog` default fade/scale, or `showGeneralDialog` with a 150ms fade + 6px rise |
| Sheet | slide from the inline-end edge, in 300ms / out 200ms | `overlay.tsx:79-82,88,108` | Replace with native | Route transition or `showModalBottomSheet` |
| Scrim | fade | `overlay.tsx:15` | Replace with native | Barrier fade |
| Menu | fade + zoom from 95% | `overlay.tsx:143` | Replace with native | `showMenu` / `MenuAnchor` default |
| Popover / tooltip | fade (tooltip after 350ms) | `overlay.tsx:192,202,206` | Replace with native | Bottom sheet / long-press `Tooltip` |
| Command palette | fade + slide down 8px | `command-palette.tsx:53` | Replace with native | Search route transition |
| Button press | 180ms on colours/shadow/transform; pressed `translateY(1px)` | `button.tsx:12` | Preserve | `AnimatedContainer` 180ms + 1px offset while pressed |
| Table row hover | colours 150ms | `record-table.tsx:18` | Replace with native | Ink / pressed highlight in `surfacePressed` |
| Bar fills | width 700ms ease-out | `charts.tsx:106` | Preserve | `TweenAnimationBuilder` / `AnimatedFractionallySizedBox` 700ms `Curves.easeOut` |
| Points ring | stroke-dashoffset 700ms ease-out | `discipline.tsx:240` | Preserve | `TweenAnimationBuilder` driving a `CustomPainter` arc |
| Switch thumb | transform transition | `form.tsx:95` | Preserve | `AnimatedAlign` ~150ms |
| Spinner | `animate-spin`, 1s linear infinite **[I]** | `button.tsx:52`; `feedback.tsx:55` | Preserve | `RotationTransition` 1s linear, or `CircularProgressIndicator` |
| Skeleton | `animate-pulse`, 2s **[I]** | `feedback.tsx:51` | Preserve | Opacity pulse 2s, repeat-reverse |
| Charts | trend area animation off; ads charts use Recharts' default | `charts.tsx:78` | Simplify | Chart library default, off under reduced motion |

### 9.3 Reduced motion

Web **[V]** — two sources, either one disables motion:

```ts
// resources/js/lib/motion.ts:23-25
export const reducedMotion = () =>
    typeof window !== 'undefined' &&
    (document.documentElement.dataset.motion === 'reduce' || window.matchMedia('(prefers-reduced-motion: reduce)').matches);
```

```css
/* resources/css/app.css:581-600 — same four declarations for the OS query and for [data-motion='reduce'] */
animation-duration: 0.01ms !important; animation-iteration-count: 1 !important;
transition-duration: 0.01ms !important; scroll-behavior: auto !important;
```

- The OS setting (`prefers-reduced-motion`) and the **account preference**
  `preferences.reducedMotion`, which sets `<html data-motion="reduce">` — `main.tsx:41-45`; edited on
  the account page (`account-page.tsx:159,177`).
- Every GSAP call site returns early (or uses `gsap.set`); Lenis is not created; Threads is paused;
  Segmented uses `MotionConfig reducedMotion`.
- Gap: CountUp and SplitText check only the OS query, not the account flag (`CountUp.tsx:387`;
  `SplitText.tsx:151`).

Flutter **[R]**: one `reduceMotion` getter =
`MediaQuery.of(context).disableAnimations || account.preferences.reducedMotion`. When true: all
`Duration`s from the motion tokens resolve to `Duration.zero`, count-ups show the final value, the
auth background is static, page transitions fall back to a plain fade or none. Because every
animation reads the same getter, the web's CountUp/SplitText gap does not carry over. The account
flag is written with the same `PATCH /me/preferences` call as theme and locale.

Proposed motion tokens **[R]**: `AppMotion.fast = 180ms`, `base = 320ms`, `slow = 600ms` (from
`motion.ts:13-20`), plus `press = 180ms`, `sheetIn = 300ms`, `sheetOut = 200ms`, `bar = 700ms`,
`countUp = 1100ms`.

---

## 10. Dark mode

### 10.1 Web mechanics **[V]**

| Aspect | Behaviour | Source |
|---|---|---|
| Preference type | `'light' \| 'dark' \| 'system'`, default `'system'` | `resources/js/lib/ui-store.ts:5,21` |
| Variant selector | **data attribute** `[data-theme='dark']`, not the `.dark` class (`.dark` is toggled but nothing keys off it) | `app.css:7`; `ui-store.ts:43` |
| Device storage | `localStorage` key `findo.ui` (zustand `persist`: `locale`, `theme`, `sidebarCollapsed`) | `ui-store.ts:17-29` |
| Applying | `applyDocumentPrefs(locale, theme)` sets `<html lang>`, `dir`, `data-theme`, toggles `.dark`, sets `<meta name="theme-color">` to `#152832` (dark) or `#e6e5e4` (light) | `ui-store.ts:37-45` |
| `system` | resolved with `matchMedia('(prefers-color-scheme: dark)')`, re-applied when the OS changes | `ui-store.ts:31-34`; `main.tsx:46-53` |
| Account mirror | `PATCH /me/preferences {locale, theme, preferences}`; the topbar calls it on change; on sign-in the account's `locale` / `theme` overwrite the device store; server validates `theme in:light,dark,system` | `resources/js/lib/session.ts:72-78,91-93`; `topbar.tsx:65-73`; `app/Http/Controllers/Api/AuthController.php:155` |
| Switcher UI | topbar dropdown with radio items light / dark / system; trigger icon Sun (dark), Moon (light), Monitor (system) | `topbar.tsx:164-177` |
| Pre-paint | inline script in the Blade shell sets theme / lang / dir before first paint | `app.blade.php:11-25` |
| HTML defaults | `<html lang="ar" dir="rtl" data-theme="light">`, `color-scheme: light dark`, `theme-color #0f2a47` | `app.blade.php:2,7,8` |

What changes in dark, beyond the token swap: the page gradient loses its third radial layer;
`--navy` inverts to a pale tint (so tooltips become light); `--on-accent` becomes dark teal, so
filled accent controls carry dark text; the primary button becomes a pale-coral gradient with dark
text. What does **not** change: `--backdrop`, `--radius`, `--shadow-panel`, the primary button
border and shadow, and most hard-coded literals (§12.1).

### 10.2 Recommended Flutter approach **[R]**

- `MaterialApp(theme:, darkTheme:, themeMode:)` with `ThemeMode.light / dark / system`, each
  `ThemeData` carrying the `AppColors` extension from §3.
- Persist the choice on the device (so the first frame is correct before the session loads) **and**
  mirror it to the account with `PATCH /me/preferences {theme}`; on sign-in, the account value wins —
  the same rule as the web (`session.ts:72-78`).
- `system` follows `MediaQuery.platformBrightness` and updates live.
- Set `SystemUiOverlayStyle` per theme: status/navigation bar colours from `--paper`
  (`#E6E5E4` / `#152832`, the values the web writes to `theme-color`), with dark icons in light mode
  and light icons in dark mode.
- Keep the same three-option switcher (light / dark / system) with the Sun / Moon / Monitor icons.
- Read the stored theme synchronously at start-up (native splash → first frame) to avoid the flash
  the web has (§12.3).

---

## 11. Icons

### 11.1 Library **[V]**

- **lucide-react** `^0.515.0` (lock 0.515.0) — `package.json:30`; `components.json:13`.
- Stroke: icons left at Lucide's default width 2 are redrawn at **1.65**:
  `svg.lucide[stroke-width='2'] { stroke-width: 1.65; }` — `app.css:275-278`. Exceptions: checkbox
  tick stroke 3 (`form.tsx:80`).
- Colour: `currentColor`; muted in lists and menus, `--ember` for the active module,
  `--ember-strong` inside icon chips.

| Context | Size (px) | Source |
|---|---|---|
| Buttons, search fields | 17 | `button.tsx:12` |
| Topbar controls | 19 | `topbar.tsx:21` |
| Sidebar modules / chevrons | 18 / 12 | `sidebar.tsx:110,125,127` |
| Menus, lists, selects | 16 | `overlay.tsx:156` |
| Inline (sort arrows, stars, paperclip) | 14 | `record-table.tsx:49-59` |
| Close `X` | 20 | `overlay.tsx:18-19` |
| Desk icon chips | 22 | `home-desk.tsx:182,291` |
| Error state / empty state | 24 / 28 | `feedback.tsx:99-141` |

### 11.2 Icon-key map **[V]**

`resources/js/lib/icons.ts:25-45`. The API and the catalog send these keys; Flutter needs the same
map.

| Key | Lucide component | Kind |
|---|---|---|
| `home` | `House` | module |
| `sales` | `TrendingUp` | module |
| `clients` | `Handshake` | module |
| `projects` | `FolderKanban` | module |
| `engineering` | `Code` | module |
| `support` | `LifeBuoy` | module |
| `am` | `BriefcaseBusiness` | module |
| `marketing` | `Megaphone` | module |
| `finance` | `Wallet` | module |
| `hr` | `Users` | module |
| `comms` | `MessagesSquare` | module |
| `ai` | `Sparkles` | module |
| `admin` | `Settings` | module |
| `check` | `CircleCheck` | KPI |
| `clock` | `Clock` | KPI |
| `shield` | `ShieldAlert` | KPI |
| `calendar` | `CalendarDays` | KPI |
| `file` | `FileText` | KPI |
| `bell` | `Bell` | KPI |
| any other key | `FileText` | fallback (`icons.ts:47`) |

The 13 module keys match the modules in `resources/erp/catalog.json` exactly. KPI keys actually sent
by the API (`app/Erp/Metrics.php:110-268`, `app/Erp/ProjectManagerDashboard.php:59-62`): `check`,
`sales`, `clock`, `finance`, `shield`, `engineering`, `calendar`, `clients`, `hr`, `projects`, `file`,
`support`, `ai`, `bell` — all covered.

Other Lucide icons imported across the app (name ×files) **[V]**: Plus 12, X 11, Check 10, Search 9,
Lock 8, ChevronRight 6, FileText 5, ChevronLeft 5, ChevronDown 5, UserRound 4, Upload 4, Trash2 4,
MessageCircle 4, MapPin 4, ExternalLink 4, Settings2 3, RefreshCw 3, Phone 3, Pencil 3, Mail 3,
Image 3, FolderPlus 3, Download 3; ×2: Users, UserPlus, UserCheck, TriangleAlert, ShieldCheck, Send,
Play, Paperclip, Megaphone, LogOut, LogIn, LoaderCircle, Link2, Languages, KeyRound, Info,
FolderKanban, Folder, Film, Eye, ChevronsUpDown, CalendarRange, CalendarDays, Ban, ArrowRight; ×1:
Zap, Workflow, Video, Undo2, TrendingUp, Ticket, Thermometer, Target, Sun, Star, SquareKanban, Square,
Smartphone, SlidersHorizontal, Save, Rocket, Radio, Printer, Pin, PencilLine, PanelRight,
PanelLeftOpen, PanelLeftClose, Palette, Network, MousePointerClick, Moon, Monitor, Mic,
MessagesSquare, Menu, MapPinned, MapPinPlus, MailCheck, LocateFixed, Loader2, ListTodo, ListChecks,
LayoutList, LayoutGrid, Instagram, Inbox, Images, HardDrive, Handshake, GripVertical, Globe,
GitBranch, Gift, GalleryHorizontal, FolderUp, FolderOpen, Flag, Files, FileUp, FileDown, Facebook,
EyeOff, Ellipsis, Database, CreditCard, CornerDownLeft, Copy, Compass, Cloud, Clapperboard,
CirclePlus, CircleMinus, CircleAlert, ChevronsDownUp, CheckCircle2, CheckCheck, Building2, Braces,
Bot, Bookmark, BellRing, Bell, ArrowUpRight, ArrowUpDown, ArrowUp, ArrowLeft, ArrowDown, Activity.

### 11.3 Flutter recommendation **[R]**

- Use a pub.dev package that ships the Lucide set as an icon font or SVGs — `lucide_icons_flutter`
  is the suggested candidate, **to be verified in Phase 1** (maintenance status, licence, and which
  Lucide release it tracks). No version is claimed here.
- Phase 1 checks **[?]**: (a) every name above exists in the chosen package — Lucide has renamed
  icons over time (`House`, `CircleCheck`, `TriangleAlert`, `LoaderCircle`) and has been retiring
  brand icons (`Instagram`, `Facebook`); (b) whether the package can render the **1.65 stroke** — an
  icon font is normally drawn at Lucide's default 2. If it cannot, the options are a lighter weight
  variant if the package offers one, rendering Lucide SVGs with `flutter_svg` at stroke 1.65, or
  accepting stroke 2.
- Wrap the map in one `AppIcons.forKey(String key)` function with the same `FileText` fallback, so
  an unknown key from a newer backend never crashes the app.
- Mirror directional icons in RTL (`Transform.flip(flipX: …)` driven by `Directionality`) for the
  same set the web mirrors (§5.6).

---

## 12. Inconsistencies and risks found

### 12.1 Hard-coded colours outside the token set **[V]**

Most are light-mode greys with **no dark variant**; only the table row border has one
(`dark:border-rim`).

| Where | Value | Use |
|---|---|---|
| `app.css:343-355` | #B65B43, #913C29, #CA8067, #963E2A, #FFC0A9, #EF9274, #F6A58A | Primary button (§2.2) |
| `app.css:371` | #BD5944 18% | Danger button border |
| `app.css:511` | #143F58 → #ED9275 | Bar fill |
| `app.css:426,436,445,451` | #ED795F 15.7%; #D9AC99 18.8%; #EAC1A3 25.1%; #5797E0 12.9% | Page-heading glow, hero background, hero art, hero grid |
| `app.css:462-465,472,486-487` | #123B53; white 60% → #EFA281 50.2%; #BF7244 13.7%; #9CCFFF 54.9%; #BD907C 31.4%; #FFE7C8 / #EE8466 / #BD4B36; #0C5FA7 20.8% | Hero cube, orbits, orbs |
| `app.css:516,521,524` | #8097A7 18.8%; white 28.6% → #C9D9DF 31.4%; white 2.4% → #AD624D 9.8% | Assistant dots and panel |
| `feedback.tsx:24` | #83939B 14.5% | Pill border |
| `feedback.tsx:147-151` | #C26855 33.3%; #D47860 6.3%; #D3836E | Callout "bad" border/background; info/ember rule |
| `segmented.tsx:47,54` | #797F81 12.2%; #494949 3.1% | Inactive segment border; active pill shadow |
| `sidebar.tsx:131` | #8F9696 16.5% | Sub-page guide line |
| `record-table.tsx:18,53` | white 32.2%; #8796A3 14.5% | Row border; header border |
| `kanban.tsx:158`; `sprint-board.tsx:167` | #31404C 2.4% / 6.3% | Card shadows |
| `home-desk.tsx:252,275` | #73818E 16.9% | Assistant message divider |
| `inbox-page.tsx:536` | #F1B19C 18.8% | Outgoing chat bubble |
| `auth-layout.tsx:25-26` | #ED795F, #F4A787 | Threads line colours |
| `audience-map.tsx:25-26` | `EMBER = '#c8553d'`, `NAVY = '#1f4e6b'` | Map shapes — **not** the token values |
| `discipline.tsx:156-158`; `ads-page.tsx:143,158` | white; white 25 / 10 / 20% | Text on filled attendance day; buttons on the navy ads hero |

**[R]** In Flutter, every one of these that is kept becomes a named field with a light and a dark
value; the grey borders can collapse onto `divider` / `dividerStrong`.

### 12.2 Token-level issues **[V]**

1. **`info` is terracotta, not blue**, and `--harbor` == `--ember-strong` in both themes
   (`app.css:59,62,123,126`); `info` and `ember` pills look identical.
2. **Duplicate tokens:** `--heading` == `--navy`, `--sheet` == `--surface`,
   `--gray-soft` == `--surface-2`.
3. **Defined but unused:** `--chip` (0 uses), `--gray-soft` (0), `.hairline` (0), `bdi.num` (0);
   `--canvas` only inside `.sheet-glass`. Near-unused: `--slate` (1), `--navy-muted` (1),
   `--pt-black` (1), the `-soft` status tints (1–3 each), `font-mono` (1).
4. **`--shadow-panel` is identical in light and dark** (`app.css:82` vs `144`): the dark copy keeps
   a 40% white inset highlight while the other dark shadows drop to ~7%. `--backdrop` and `--radius`
   have no dark override.
5. **The dark primary button keeps the light border `#ca8067` and the light shadow** — only text and
   gradient are overridden (`app.css:350-356`).
6. **The `navy` button variant renders as primary** (`button.tsx:21-22`), yet transactional emails
   use a real navy button `#123b53`, and email success / error buttons are `#16a34a` / `#c2410c`, not
   `--ok` / `--bad` (`resources/views/vendor/mail/html/themes/findo.css:210-246`). Email is out of
   scope for the app but shows the brand is applied differently per channel.
7. **Three slightly different brand colour sets** exist: UI tokens (`#123B53`, `#A84731`, `#ED795F`),
   map constants (`#1f4e6b`, `#c8553d`), and the logo's own pixels (navy ≈ `#0F3C5B`, terracotta
   `#BF553D`, coral ≈ `#F9785B`).
8. **`text-heading` on every `h1`** (`app.css:237-239`) is overridden to `--ink` for the topbar
   dashboard title (`topbar.tsx:24`).

### 12.3 Theme and shell issues

9. **Pre-paint theme script reads the wrong shape** **[I]**: `app.blade.php:15-22` reads `p.theme` /
   `p.locale` from `localStorage['findo.ui']`, but zustand `persist` stores
   `{ "state": {…}, "version": 0 }` (`ui-store.ts:17-29`, no custom storage), so both are undefined.
   First paint therefore always uses the OS theme and Arabic/RTL, then React corrects it — a saved
   "light" on a dark-OS device flashes dark. Do not copy this behaviour.
10. **Three different `theme-color` values** **[V]**: the Blade shell ships `#0f2a47`
    (`app.blade.php:8`, not a token); JS then sets `#e6e5e4` or `#152832` (`ui-store.ts:44`).
11. **`.dark` class is toggled but unused** **[V]** (`app.css:7`).
12. **Toasts are not themed** **[V/I]**: `sonner` runs with `richColors` and no `theme` prop or CSS
    overrides (`main.tsx:80-88`), so toast colours are sonner's own and likely stay light in dark
    mode.

### 12.4 Typography, layout and component issues **[V]**

13. **Type scale declared but bypassed** — ~45 ad-hoc font sizes (§5.4) and seventeen odd spacing
    literals (§6.1). A 1:1 port would import the noise; §5.7 and §6.1 recommend normalising.
14. **Weight 300 and IBM Plex Mono 500 are imported but never used** (`main.tsx:1,7`).
15. **Three tab styles** (§7.10); `Segmented`'s `tone` prop is dead (`segmented.tsx:27-28`).
16. **No z-index scale** — everything floating is `z-50` (§6.6).
17. **`components.json` says shadcn `new-york` / `slate`** but none of the stock shadcn tokens exist.

### 12.5 Motion issues **[V]**

18. **Account-level "reduce motion" is not honoured by CountUp and SplitText** (`CountUp.tsx:387`;
    `SplitText.tsx:151`).
19. **Unused motion constants** `fast`, `slow`, `exit`, `spring` (`motion.ts:13-20`); duplicate
    unused helper `prefersReducedMotion` (`utils.ts:40-42`); `ogl` is a dependency but never imported.
20. **A CountUp comment says "Arabic-Indic digits"** (`CountUp.tsx:28`) while the app deliberately
    formats Arabic with Latin digits (`i18n.ts:22-24`). The code is right; the comment is stale.

### 12.6 Risks for the Flutter port **[R]**

| Risk | Why | Mitigation |
|---|---|---|
| Glass cost | The identity depends on `backdrop-filter` at 8 / 18 / 20 / 32px over a fixed gradient | §8.3: blur only on app bar, bottom bar and auth card; solid fallbacks elsewhere |
| Translucent tokens on the wrong background | `--glass`, `--surface-2`, `--rim`, `--hover` only look right over `--page-bg` | Always paint the page gradient behind; use §8.4 fallbacks over scrolling content |
| Material defaults leaking in | Blue info, elevation shadows, underlined tabs, filled chips are all foreign to this identity | Derive `ColorScheme` from `AppColors`; set elevation to 0; custom pill, segmented, checkbox, switch |
| Inset highlights | Flutter `BoxShadow` has no `inset` | §6.3: 1px top-edge gradient or omit |
| Icon stroke 1.65 | Icon fonts are fixed at stroke 2 | §11.3 |
| Logo on dark backgrounds | The only logo has a baked-in white plate; the web always puts it on a white pill, also in dark mode | Follow the web (white pill) until the brand owner supplies dark variants — see `ASSETS_INVENTORY.md` |
| Dark variants of literals | Many hard-coded greys have no dark value | §12.1: collapse onto `divider` tokens |

---

## 13. Live verification

Checked on the live site `https://erpnew.findosystem.com/login` on 2026-12-01. The page rendered in
the **dark** theme because the OS was dark (theme preference `system`). **Nothing behind sign-in was
inspected live — no test account was provided.** Everything in this document about signed-in screens
comes from source only.

| Live observation | Source value | Result |
|---|---|---|
| Body background `rgb(21, 40, 50)` = #152832 | `--paper` dark, last layer of `--page-bg` (`app.css:89,95`) | matches |
| Body text `rgb(238, 244, 246)` = #EEF4F6 | `--ink` dark (`app.css:111`) | matches |
| Body font-family `"IBM Plex Sans Arabic", "Segoe UI", Tahoma, system-ui, sans-serif` | `--font-sans` (`app.css:150`) | matches |
| Body font-size 14px | `text-base` = 0.875rem (`app.css:205,222`) — also confirms the 16px root assumption | matches |
| Loaded font weights 400 / 500 / 600 / 700 | Imported 300–700 (`main.tsx:1-5`); 300 is never used, so the browser never fetches it | consistent |
| Primary submit button: height 48px, pill, text `rgb(21, 44, 57)` = #152C39, 16px / 600, gradient background | `Button size="lg"` = `h-12 px-6 text-md` (`button.tsx:28`); dark `.btn-primary` colour and gradient (`app.css:350-353`) | matches |
| Text input: height 44px, pill, border `rgba(177, 203, 208, 0.224)` | `h-11 rounded-full` (`form.tsx:11`); `--rim` dark `#b1cbd039` = #B1CBD0 at 57/255 = 0.224 (`app.css:107`) | matches |
| `--ring` #ffb19b, `--muted` #bdcbd1, `--radius` 17px | `app.css:140,113,84` | matches |
| `<meta name="theme-color" content="#0f2a47">` in the HTML shell | `app.blade.php:8`. Not a token; JS later rewrites it to `#152832` / `#e6e5e4` (`ui-store.ts:44`) | matches the shell; see §12.3 item 10 |
| Login = two glass panels over a dark teal gradient, animated "threads" lines, FindoGroup logo on a white pill | `auth-layout.tsx:21-39` (two-column layout from 1024px, `.panel` cards, Threads background, logo `h-12` in a white pill with rim) | matches |

No live value contradicted the source tokens. The light theme was not observed live.

---

## 14. Unresolved questions

| # | Question | Why it matters |
|---|---|---|
| 1 | **[?]** Is there a brand guidelines document (official colours, logo clear space, minimum sizes)? | The UI tokens, the map constants and the logo pixels are three slightly different palettes (§12.2 item 7). Not found in source. |
| 2 | **[?]** Should the app reproduce the ~45 ad-hoc font sizes or normalise to the 10-step scale (§5.7)? | Decides `AppTextStyles`. This document recommends normalising. |
| 3 | **[?]** How far should glass go on low-end Android (§8.3), and what is the minimum supported device? | Decides where `BackdropFilter` is allowed. |
| 4 | **[?]** Is stroke 1.65 required for icons, or is Lucide's default 2 acceptable on mobile? | Decides icon font vs SVG rendering (§11.3). |
| 5 | **[?]** Which Flutter Lucide package, and does it contain every icon name used (including `Instagram` / `Facebook`)? | Phase 1 verification. |
| 6 | **[?]** Should `system-ui` micro-labels (wordmark, record codes, count badge) use the platform font or IBM Plex in the app? | Minor, but visible in record codes on every list row. |
| 7 | **[?]** Does Dart `intl` give Latin digits for the Arabic locale the app will use, or must digits be forced? | The web guarantees Latin digits (`ar-EG-u-nu-latn`). |
| 8 | **[?]** Tailwind 4 default line-heights (§5.3), the `rounded` = 4px default, `max-w-lg/xl/md` pixel values and tw-animate-css default durations were inferred — no build was run. | Low risk; confirm against a built stylesheet or the live site if exact parity is needed. |
| 9 | **[?]** What do the signed-in screens actually look like in light theme and on a phone-width browser? | Nothing behind sign-in was verified live; a test account would allow screenshots for visual comparison in Phase 1. |
| 10 | **[?]** Should mobile toasts follow the web position rule (top-centre on phones) and which colours, given the web's are un-themed (§7.15)? | Needs a product decision; the web gives no identity to preserve. |
| 11 | **[?]** Are dark-mode values wanted for the hard-coded light greys (§12.1), or should they collapse onto `--line` / `--line-strong`? | Affects dark-mode fidelity of pills, segmented controls and table headers. |
| 12 | **[?]** Is the dashboard hero art (cube, orbits, orbs) part of the identity to keep on mobile, or decoration that can be dropped? | The web already shrinks it below 660px. |
