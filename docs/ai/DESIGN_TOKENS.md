# DESIGN_TOKENS (authoritative; extracted from the live ERP web app's computed CSS)

Font: **IBM Plex Sans Arabic** (bundled in assets/fonts, weights 400/500/600/700), fallback Segoe UI, Tahoma, system-ui.
Text sizes: body 14/400, button 14.56/500, h1 24/700, h2 18.24/700 (design width 390, screenutil `minTextAdapt`). Text color = ink.
Direction: RTL default. Light theme only.

CSS 8-digit hex is **RRGGBBAA**; Flutter is **0xAARRGGBB**. Use the converted values below.

## Colors
| Token | Value | | Token | Value |
|---|---|---|---|---|
| paper | #E6E5E4 | | ok / okSoft | #08725C / 0x1708725C |
| canvas | #E7E5E3 | | warn / warnSoft | #855006 / 0x17855006 |
| surface = sheet | #FAF9F8 | | bad / badSoft | #A13D39 / 0x17A13D39 |
| surface2 | 0x5CFFFFFF | | violet / violetSoft | #6445A0 / 0x176445A0 |
| surface3 | 0x1459717C | | ptBlack | #1C262B |
| hover | 0x9CFFFFFF | | ink | #25343B |
| chip | 0xCFFFFFFF | | ink2 | #3A4950 |
| glass | 0x40FFFFFF | | muted | #575C60 |
| rim | 0xB8FFFFFF | | heading = navy | #123B53 |
| line | 0x208796A3 | | navy2 | #1A4A66 |
| lineStrong | 0x478796A3 | | navyInk | #EEF4F6 |
| backdrop | 0x36243E4D | | navyMuted | #BDCBD1 |
| ember | #ED795F | | slate | #53667F |
| emberStrong = harbor = ring | #A84731 | | onAccent | #FFFFFF |
| emberSoft / harborSoft | 0x1FED795F / 0x1AA84731 | | graySoft | 0x5CFFFFFF |

## Gradients
- innerGlass: linear 145° → 0x80FFFFFF, 0x35FFFFFF @60%, 0x2CB8CCD8
- fieldGlass: linear 145° → 0xBDFFFFFF, 0x70FFFFFF
- raisedGlass: linear 145° → 0xFFFAF9F8, 0x5CFFFFFF
- pageBackground = base #E6E5E4 + three stacked RadialGradients (physical `Alignment`, not Directional):
  1. center Alignment(-0.7, 0.96): 0x85EE9C7D → transparent at 0.48
  2. center Alignment(0.76, 0.90): 0x52426883 → transparent at 0.55
  3. center Alignment(-0.4, -0.6): 0x60E8D2BB → transparent at 0.50

## Shadows (Flutter has no inset shadow: emulate the inset top highlight with a 1px top border/overlay 0x99FFFFFF)
shadow1: 0 8 20 0x0428333C · lift: 0 10 22 0x1233434F · panel: 0 10 24 0x04244052 · pop: 0 28 90 0x33182D42

## Radii / spacing
base 17 · card 28 · button 32 (pill) · inputs, links, sidebar rows fully rounded.
Card padding 20 · button padding 10×15 · link pill 8×16 · page header bottom padding 15 · 0.8px border in white 72% (rim).
Spacing scale 4/8/12/16/20/24/32.

## Blur
`BackdropFilter` only on the drawer and modal sheets. Cards use gradient fills without blur (performance in lists).

## Stage tones (StageBadge)
neutral, ok, warn, bad, violet, ember. Default mapping:
- Generic (Active/Pending/Completed/Archived): ok / warn / neutral / neutral
- Approval (Draft/Pending approval/Approved/Rejected): neutral / warn / ok / bad
- Pipeline 0–6 (New…Lost): neutral, violet, violet, ember, warn, ok, bad
- Client health (Healthy/Needs attention/At risk): ok / warn / bad
- Projects (Planned/Active/At risk/Delayed/Completed): neutral / violet / warn / bad / ok
- Tasks: backlog neutral, to do violet, in progress ember, code review warn, QA warn, QA failed bad, QA passed ok, Done ok (stages: Backlog, To do, In progress, Code review, Ready for QA, QA failed, QA passed, Done)

## Sidebar (drawer) spec — mirrors the web sidebar
- Opens from the START edge (left in LTR, right in RTL); width min(320, 86% of screen); warm gradient background + subtle glass overlay (blur allowed).
- Module row: fully rounded glass pill, leading icon, bold label, trailing chevron (up expanded / down collapsed). The module that owns the current
  route has an ember icon and is auto-expanded. Accordion: one module expanded at a time.
- Sub-items: under the module, indented, with a thin vertical `line` on the start side; 14px muted text. Active item: bold, emberStrong text,
  soft glass pill background. Tap → `context.go(path)` and close the drawer.
- Footer: language toggle (ar/en) + app version.

## Original CSS variables (reference for lookups)
--paper #e6e5e4 · --canvas #e7e5e3 · --sheet #faf9f8 · --surface #faf9f8 · --surface-2 #ffffff5c · --surface-3 #59717c14 · --hover #ffffff9c ·
--chip #ffffffcf · --glass #ffffff40 · --rim #ffffffb8 · --line #8796a320 · --line-strong #8796a347 · --ink #25343b · --ink-2 #3a4950 ·
--muted #575c60 · --heading #123b53 · --slate #53667f · --navy #123b53 · --navy-2 #1a4a66 · --navy-ink #eef4f6 · --navy-muted #bdcbd1 ·
--ember #ed795f · --ember-strong #a84731 · --ember-soft #ed795f1f · --on-accent #fff · --harbor #a84731 · --harbor-soft #a847311a ·
--ok #08725c · --ok-soft #08725c17 · --warn #855006 · --warn-soft #85500617 · --bad #a13d39 · --bad-soft #a13d3917 · --pt-black #1c262b ·
--violet #6445a0 · --violet-soft #6445a017 · --gray-soft #ffffff5c · --ring #a84731 · --backdrop #243e4d36 · --radius 17px ·
--page-bg: radial-gradient(ellipse at 15% 98%, #ee9c7d85, transparent 48%), radial-gradient(ellipse at 88% 95%, #42688352, transparent 55%),
radial-gradient(ellipse at 30% 20%, #e8d2bb60, transparent 50%), #e6e5e4
Computed: button radius 32px, card radius 28px, card padding 20px, button padding 10px 15px, body 14px/400, h1 24px/700, h2 18.24px/700.
