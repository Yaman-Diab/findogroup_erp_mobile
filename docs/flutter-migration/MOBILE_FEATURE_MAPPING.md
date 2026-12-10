# Mobile Feature Mapping

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`. Paths are relative to that repository. The per-page tables in
> §5 were generated from `resources/erp/catalog.json`, so every one of the 107 pages appears once.
>
> Legend — **[V]** verified in source · **[I]** inferred · **[R]** recommendation · **[?]** unresolved.
> Everything in the "Class", "Mobile experience" and "Phase" columns is a **recommendation [R]**
> awaiting the product owner's decision — not a redesign that has been agreed.

## 1. Principles

1. **Not a WebView, not a port of 107 pages.** 69 pages are one generic records experience
   (`CATALOG_ANALYSIS.md` §3); the phone gets one excellent list → detail → form, plus a small set
   of hand-crafted flows.
2. **Phone work is short and frequent**: check in, see what is assigned to me, change a status,
   attach a photo or voice note, approve or reject, request leave, read a payslip, answer a
   notification. Configuration, bulk entry, wide tables, canvases and builders stay on the web.
3. **The server decides what is allowed.** Screens show only the actions in the record's
   `abilities` and print the server's messages.
4. **Role decides the home.** A designer and a CEO should not see the same first screen
   (the web already does this: `resources/js/pages/module-page.tsx:40-42`,
   `features/dashboard/home-desk.tsx`).
5. Arabic RTL and English LTR, light and dark, from the first screen.

## 2. Classification used

| Class | Meaning |
|---|---|
| **1 Full** | Purpose-built mobile flow; a primary reason to open the app |
| **2 Simplified** | Mobile version with a reduced scope or a different interaction than the web |
| **3 Responsive (generic)** | Served by the generic records screens with no bespoke work beyond a card preset |
| **4 Desktop-only** | Not offered in the app; the menu entry is hidden |
| **5 Discuss** | Feasible, but depends on a product decision or a backend change |

### Result **[R]**

| Class | Pages | Share |
|---|---|---|
| 1 Full | 14 | 13 % |
| 2 Simplified | 29 | 27 % |
| 3 Responsive (generic) | 39 | 36 % |
| 4 Desktop-only | 18 | 17 % |
| 5 Discuss | 7 | 7 % |
| **Total** | **107** | |

The 14 "Full" pages plus the generic engine are the product; everything in class 3 comes almost
for free once the engine exists.

## 3. Proposed app navigation **[R]**

Bottom navigation with at most five destinations; the set depends on what the account can do
(`session.modules`, `permissions`, and the approvals count).

| Tab | Content | Shown when |
|---|---|---|
| **Home** | role desk: my open work, pinned records, pending approvals, check-in card, KPIs for managers | always |
| **Work** | "My tasks" / "My requests" / "My leads" / "My tickets" — the list that matches the role | the role owns a work type |
| **Approvals** | approvals inbox with a badge | the account can approve anything |
| **Notifications** | list with unread badge | always |
| **More** | modules and pages from the catalog (only mobile-enabled ones), attendance, leave, payslips, files, calendar, account, devices, language, theme | always |

A floating/header **quick create** offers the record types the account may create and that make
sense on a phone (web list: `components/layout/topbar.tsx:17` — leads, deals, clients, projects,
tasks, tickets, invoices, expenses, calendar, leave, timesheets). Global **search** (`GET /search`)
replaces the web command palette.

Role → first "Work" list **[R, derived from `Permissions::OWN_ROWS` and the web's role sections]**:

| Role | Home emphasis | Work tab |
|---|---|---|
| developer, qa | check-in, my tasks due | My tasks |
| designer, motion | check-in, requests assigned to me | My design / video requests |
| account (AM) | requests awaiting my approval, clients | Requests I asked for |
| media_buyer | campaigns summary, budget requests | Budget requests |
| sales | my leads and follow-ups due | My leads |
| sales_manager | pipeline KPIs, approvals | Leads / opportunities |
| pm | projects needing attention, tasks overdue | Team tasks |
| ceo, super | KPIs, approvals | Approvals (Work tab hidden) |

## 4. Interaction patterns for enterprise features **[R]**

| Web feature | How it works on the web **[V]** | Mobile pattern |
|---|---|---|
| Dashboards / KPIs | `GET /dashboards/{section}`: KPI strip, one 6-month area chart, bar lists, four record lists; titles, icons and routes come from the server | 2-column KPI cards → horizontally paged chart → sectioned lists. The PM variant's two wide tables become project and task cards. `route` strings in the payload are web paths and must be mapped to app routes or ignored |
| Record tables | horizontally scrolling table, 15 rows/page, column sort, URL-held filters (`records-page.tsx`, `record-table.tsx`) — there is **no** mobile card layout on the web | Card list with infinite scroll (`per_page` 20–30), pull-to-refresh, sticky search |
| Filters | toolbar: search, status, priority, project picker, date range | Search field + filter chips; full filter set in a bottom sheet with Apply / Clear; active-filter count on the button |
| Sorting | click column header | "Sort by" in the filter sheet (fields from `columns` + name, updated) |
| Kanban boards | dnd-kit drag between lanes, optimistic transition (`kanban.tsx`) | Stage segmented control (one lane at a time) + "Move to…" action sheet built from `abilities.transitions`. No drag-and-drop in v1 |
| Record detail | side drawer: workflow bar → warnings → field grid → line items → long text → related → comments → activity (`record-sheet.tsx`) | Full-screen page in the same order; header with name, code, status chip; sticky bottom action bar for the primary workflow action; overflow menu for pin, copy link, delete |
| Workflow transitions | "Move to" buttons / status select, one tap, no confirm | Status chip opens an action sheet; destructive or backward moves ask for confirmation |
| Approvals | Approve (one tap) / Reject with optional note (`approvals-page.tsx`), optimistic removal | Dedicated inbox; swipe right approve / left reject, or two clear buttons; reject opens a note sheet; undo is **not** possible (server decision) so approve asks for a light confirm |
| Complex forms | one long form in the drawer, 2-column grid, required-only client validation, server errors mapped to fields | Single-column, grouped into sections (key fields first, optional collapsed), sticky Save, inline server errors, unsaved-changes prompt (the web has none) |
| Relation pickers | popover combobox, server search `…/options?q=` (max 50), dependent filters | Full-height search sheet with debounce; shows name + code; honours `filterBy` / `pickStatus` |
| Line items (invoices, proposals) | inline repeatable rows with service autocomplete | Separate "Items" sub-screen: list of lines, add/edit one line per sheet; totals are shown from the server after saving |
| Dates | typed `dd/mm/yyyy` + native picker | Native date / time pickers; value sent as `YYYY-MM-DD` / `HH:MM` |
| File attachments | upload on pick with progress; `files` up to 20; images, video, audio, documents; in-browser voice-note recording | Bottom sheet: camera, gallery, files, record voice note; upload queue with progress and cancel; in-app image viewer, video/audio player (Range supported), other types open externally after an authenticated download |
| Comments and activity | list + textarea; activity timeline (changes not rendered) | Chat-like comment list with a pinned composer; activity as a collapsed timeline |
| Notifications | topbar bell → list page; 60 s polling | Push (FCM) + list; tap → target record; badge from `GET /counts` on resume |
| Tasks and project tracking | table / board, inline status select | "My tasks" grouped by due (overdue, today, upcoming); swipe to change status |
| Attendance | Today card with server clock, geolocation, idempotent punch (`attendance-page.tsx`) | The flagship mobile flow: large Check in / Check out button, live server time, geofence status, clear refusal messages from the server, month points ring |
| Financial information | tables and print layouts | Read-first cards with server totals; payslips behind an optional biometric gate and screenshot protection |
| Messaging / unified inbox | three-pane page polling every 30–60 s | Thread list → conversation → composer. Only worth shipping with push for inbound messages (backend change G11) |
| AI workflows | `@xyflow/react` node canvas | No canvas on mobile. Possible: list of flows, "Run", and the run's step timeline; approval nodes arrive in the approvals inbox |
| Ads | per-platform dashboards and multi-step campaign builders with maps | Read-only performance cards at most; builders stay on the web |
| Org chart | collapsible indented tree with search (already a list, not a canvas) | Same pattern, ports directly |
| Calendar | month / week / day grids | Agenda list + compact month with dots |
| Command palette (Ctrl/Cmd+K) | search records and pages | Search screen |
| Printing | `window.print()` for printable types | Not on mobile in v1 (share a PDF later if the server provides one) |

## 5. Page-by-page mapping (107 pages)

"Phase" refers to `MIGRATION_ROADMAP.md`. "—" = not planned for the app.

### Workspace (مساحة العمل) — `home`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| My dashboard · `home/overview` | `dash` | 1 Full | Role-based home: desk tabs (tasks / requests / approvals / projects), pinned records, counts, KPI cards | 2 |
| My tasks · `home/tasks` | `tasks` | 1 Full | "My tasks" list (preset mine=1) → task detail with status change, comments, attachments, voice notes | 2 |
| My calendar · `home/calendar` | `calendar` | 2 Simplified | Agenda (day list) + compact month with dots; add event; no week grid | 4 |
| My approvals · `home/approvals` | `approvals` | 1 Full | Approvals inbox grouped by type; Approve / Reject-with-note; swipe actions | 2 |
| Notifications · `home/notifications` | `notifications` | 1 Full | Notification list, mark read / all read, tap opens the target record; push entry point | 2 |
| My files · `home/files` | `files` | 2 Simplified | Folder chips + file list; add from camera, gallery or document picker (one record per file) | 4 |

### Sales & CRM (المبيعات) — `sales`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| Sales dashboard · `sales/overview` | `dash` | 2 Simplified | KPI cards + short lists; one trend chart | 5 |
| Leads · `sales/leads` | `leads` | 1 Full | Lead cards with call / WhatsApp / email actions; stage filter instead of kanban | 4 |
| Contacts & companies · `sales/contacts` | `contacts` | 3 Responsive (generic) | Generic list → detail → form; tel:/mailto: actions | 4 |
| Opportunities · `sales/opportunities` | `deals` | 3 Responsive (generic) | Generic list → detail → form | 4 |
| Sales pipeline · `sales/pipeline` | `board:deals` | 2 Simplified | Same data as Opportunities: stage segmented list with "Move to" actions (no drag-and-drop board) | 4 |
| Quotations & proposals · `sales/proposals` | `proposals` | 2 Simplified | View, comment, approve/reject; create/edit with a simplified line-item editor | 5 |
| Services & prices · `sales/services` | `services` | 3 Responsive (generic) | Read-mostly price list | 5 |
| Sales activities · `sales/activities` | `activities` | 3 Responsive (generic) | Generic list → detail → form (follow-ups with due dates) | 4 |
| Sales analytics · `sales/analytics` | `dash` | 2 Simplified | Same server section as the sales dashboard — merged into one screen | 5 |

### Clients & contracts (العملاء والعقود) — `clients`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| Client accounts · `clients/accounts` | `clients` | 3 Responsive (generic) | Generic list → detail with related records | 4 |
| Contracts · `clients/contracts` | `contracts` | 2 Simplified | View, comment, approve; attachment preview; no print layout | 5 |
| Scope of work · `clients/scope` | `requirements` | 3 Responsive (generic) | Generic (requirements) | 5 |
| Client onboarding · `clients/onboarding` | `onboarding` | 3 Responsive (generic) | Generic | 5 |
| Customer success · `clients/success` | `health` | 3 Responsive (generic) | Generic (account health) | 5 |
| Renewals & upselling · `clients/renewals` | `renewals` | 3 Responsive (generic) | Generic | 5 |
| Change requests · `clients/changes` | `changes` | 3 Responsive (generic) | Generic with staged workflow + approval | 5 |
| Client portal · `clients/portal` | `portal` | 4 Desktop-only | Internal preview of the client portal — stays on the web | — |

### Projects & delivery (المشاريع والتسليم) — `projects`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| Project portfolio · `projects/overview` | `dash` | 2 Simplified | KPI cards + short lists; PM variant as project/task cards instead of wide tables | 5 |
| Project details · `projects/details` | `project` | 2 Simplified | Project picker → summary header, progress, tasks list, milestones, risks (tabs); no multi-pane workspace | 5 |
| Requirements & scope · `projects/requirements` | `requirements` | 3 Responsive (generic) | Generic | 5 |
| Tasks & sprints · `projects/tasks` | `tasks` | 1 Full | Task list with project / sprint / status filters; same detail as My tasks | 3 |
| Milestones & deliverables · `projects/milestones` | `milestones` | 3 Responsive (generic) | Generic with approval | 5 |
| Resource planning · `projects/resources` | `allocations` | 2 Simplified | Allocation list only; capacity planning panel stays on the web | 6 |
| Timesheets · `projects/timesheets` | `timesheets` | 1 Full | Quick "log hours" form (self-service) + my entries; approve for managers | 3 |
| Risks & issues · `projects/risks` | `risks` | 3 Responsive (generic) | Generic | 5 |
| Client acceptance · `projects/acceptance` | `acceptance` | 3 Responsive (generic) | Generic with approval | 5 |
| Project profitability · `projects/profit` | `costing` | 4 Desktop-only | Wide costing/profitability tables — web | — |

### Engineering & IT (الهندسة والتقنية) — `engineering`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| Engineering dashboard · `engineering/overview` | `dash` | 2 Simplified | KPI cards + short lists | 5 |
| Repositories · `engineering/repos` | `repos` | 3 Responsive (generic) | Generic (reference data) | 6 |
| Development workflow · `engineering/workflow` | `board:tasks` | 2 Simplified | Same data as Tasks: stage segmented list with status change (no drag-and-drop board) | 3 |
| QA & testing · `engineering/qa` | `qa` | 3 Responsive (generic) | Generic | 6 |
| CI/CD pipelines · `engineering/builds` | `builds` | 3 Responsive (generic) | Generic, read-mostly | 6 |
| Deployments & releases · `engineering/releases` | `releases` | 3 Responsive (generic) | Generic, read-mostly | 6 |
| Environments · `engineering/environments` | `environments` | 3 Responsive (generic) | Generic (reference data) | 6 |
| Incidents · `engineering/incidents` | `incidents` | 3 Responsive (generic) | Generic; assignment arrives by push | 5 |
| Technical documentation · `engineering/docs` | `docs` | 3 Responsive (generic) | Generic with attachment preview | 6 |

### Service desk (الدعم الفني) — `support`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| Support dashboard · `support/overview` | `dash` | 2 Simplified | KPI cards + short lists | 5 |
| Tickets · `support/tickets` | `tickets` | 1 Full | Ticket list (mine / all) → detail with stage actions and comments; assignment by push | 4 |
| SLA management · `support/sla` | `sla` | 3 Responsive (generic) | Read-only reference list | 6 |
| Escalations · `support/escalations` | `escalations` | 3 Responsive (generic) | Generic; assignment arrives by push | 5 |
| Maintenance contracts · `support/maintenance` | `maintenance` | 3 Responsive (generic) | Generic with approval | 6 |
| Knowledge base · `support/knowledge` | `articles` | 3 Responsive (generic) | Read-mostly articles with attachment preview | 6 |
| Customer feedback · `support/feedback` | `feedback` | 3 Responsive (generic) | Generic with rating | 6 |

### Client accounts (إدارة الحسابات) — `am`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| AM dashboard · `am/overview` | `dash` | 2 Simplified | KPI cards + short lists | 5 |
| AM calendar · `am/calendar` | `calendar` | 2 Simplified | Agenda + compact month (content calendar scope) | 4 |
| Clients · `am/clients` | `clients` | 3 Responsive (generic) | Generic | 4 |
| Graphic design · `am/design` | `creative` | 1 Full | Design requests: brief, link, attachments and voice notes, status change, send for approval | 3 |
| Motion & video · `am/motion` | `videos` | 1 Full | Video requests: same as design + script field and inline video/audio playback | 3 |
| Creative approvals · `am/approvals` | `creativeApprovals` | 1 Full | Requests in review / completed; requester approves or returns work | 3 |

### Marketing (التسويق) — `marketing`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| Meta campaigns · `marketing/meta` | `ads` | 2 Simplified | Read-only campaign performance cards; pause/resume and budget change only if approved (see open questions); campaign builder stays on the web | 6 |
| TikTok campaigns · `marketing/tiktok` | `ads` | 2 Simplified | As Meta | 6 |
| Google campaigns · `marketing/google` | `ads` | 2 Simplified | As Meta | 6 |
| Snapchat campaigns · `marketing/snap` | `ads` | 2 Simplified | As Meta | 6 |
| LinkedIn campaigns · `marketing/linkedin` | `ads` | 2 Simplified | As Meta | 6 |
| Budget requests · `marketing/budgets` | `budgetChanges` | 3 Responsive (generic) | Budget increase requests: create, approve from the approvals inbox | 4 |

### Finance & accounting (المالية والمحاسبة) — `finance`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| Financial dashboard · `finance/overview` | `dash` | 2 Simplified | KPI cards + short lists; one trend chart | 5 |
| Invoices · `finance/invoices` | `invoices` | 2 Simplified | View with totals / paid / outstanding (server values); create/edit with a simplified line-item editor | 5 |
| Payments & collections · `finance/payments` | `payments` | 3 Responsive (generic) | Generic (invoice picker limited to issued invoices by the catalog) | 5 |
| Expenses · `finance/expenses` | `expenses` | 1 Full | Self-service expense claim with receipt photo; my claims; approve for managers | 3 |
| Project costing · `finance/costing` | `costing` | 4 Desktop-only | Wide costing tables — web | — |
| Budgets · `finance/budgets` | `budgets` | 3 Responsive (generic) | View and approve; frozen once approved | 5 |
| Accounts & ledger · `finance/ledger` | `ledger` | 5 Discuss | Journal entries: read and approve are feasible; data entry is desktop work — confirm need | 6 |
| Financial reports · `finance/reports` | `dash` | 2 Simplified | Same server section as the finance dashboard — merged into one screen | 5 |

### HR & people (الموارد البشرية) — `hr`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| HR dashboard · `hr/overview` | `dash` | 2 Simplified | KPI cards + short lists | 5 |
| Employees · `hr/employees` | `employees` | 3 Responsive (generic) | Directory with call / email actions; edit for HR | 4 |
| Organization chart · `hr/org` | `org` | 2 Simplified | Collapsible tree list with search | 5 |
| Attendance · `hr/attendance` | `attendance` | 1 Full | Check-in / check-out with GPS + server clock, today card, my month points; HR board and adjustments as a later, simplified view | 2 |
| Leaves & holidays · `hr/leave` | `leave` | 1 Full | Request leave (type, dates, note), my requests and their status, working days counted by the server; approve for managers | 3 |
| Payroll · `hr/payroll` | `payroll` | 2 Simplified | Employees: my approved payslips (read-only, privacy screen). Payroll preparation stays on the web | 3 |
| Recruitment · `hr/recruitment` | `recruitment` | 3 Responsive (generic) | Generic | 6 |
| Performance reviews · `hr/reviews` | `reviews` | 3 Responsive (generic) | Generic with approval | 6 |
| Training & skills · `hr/training` | `training` | 3 Responsive (generic) | Generic | 6 |
| Employee assets · `hr/assets` | `assets` | 3 Responsive (generic) | Generic (my assets) | 6 |

### Communications (الاتصالات) — `comms`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| Unified inbox · `comms/inbox` | `inbox` | 5 Discuss | One chat-style screen (thread list → conversation → reply) with a channel filter; needs push for inbound messages first | 6 |
| WhatsApp · `comms/whatsapp` | `inbox` | 5 Discuss | Channel filter of the same screen | 6 |
| Messenger · `comms/messenger` | `inbox` | 5 Discuss | Channel filter of the same screen | 6 |
| Facebook comments · `comms/facebook` | `inbox` | 5 Discuss | Channel filter of the same screen | 6 |
| Instagram Direct · `comms/instagram` | `inbox` | 5 Discuss | Channel filter of the same screen | 6 |
| Email · `comms/email` | `inbox` | 5 Discuss | Channel filter of the same screen | 6 |
| Meetings & calls · `comms/meetings` | `calendar` | 2 Simplified | Agenda + compact month (meetings scope) | 4 |
| Templates · `comms/templates` | `templates` | 3 Responsive (generic) | Read-mostly list; used as quick replies if the inbox ships | 6 |
| Communication logs · `comms/logs` | `messages` | 3 Responsive (generic) | Read-only message log | 6 |

### AI operations (عمليات الذكاء الاصطناعي) — `ai`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| AI dashboard · `ai/overview` | `dash` | 2 Simplified | KPI cards (usage, cost) | 6 |
| AI agents · `ai/agents` | `agents` | 4 Desktop-only | Agent configuration — web | — |
| Agent workspaces · `ai/workspaces` | `workspaces` | 4 Desktop-only | Configuration — web | — |
| AI workflows · `ai/flows` | `flow` | 4 Desktop-only | Node-graph canvas editor — web. Mobile alternative: list flows, start a run, follow its steps (see open questions) | — |
| Knowledge bases · `ai/knowledge` | `knowledge` | 4 Desktop-only | Configuration — web | — |
| Tools & integrations · `ai/tools` | `integrations` | 4 Desktop-only | Configuration — web | — |
| Execution logs · `ai/logs` | `runs` | 3 Responsive (generic) | Read-only run list and step timeline; paused runs are approved from the approvals inbox | 6 |
| Usage & costs · `ai/usage` | `dash` | 2 Simplified | Same server section as the AI dashboard — merged | 6 |
| AI governance · `ai/governance` | `governance` | 3 Responsive (generic) | Read and approve | 6 |

### Admin & settings (الإدارة والإعدادات) — `admin`

| Page | Web renderer (`kind`) | Class | Mobile experience | Phase |
|---|---|---|---|---|
| Company & branches · `admin/company` | `branches` | 4 Desktop-only | Administration — web | — |
| Users & roles · `admin/users` | `users` | 4 Desktop-only | Administration (accounts, invitations) — web | — |
| Permissions · `admin/permissions` | `permissions` | 4 Desktop-only | Role × module × action matrix — web | — |
| Workspaces · `admin/workspaces` | `workspaces` | 4 Desktop-only | Administration — web | — |
| Integrations · `admin/integrations` | `integrations` | 4 Desktop-only | Administration — web | — |
| Data import / export · `admin/exchange` | `exchange` | 4 Desktop-only | Import / export — web | — |
| Audit logs · `admin/audit` | `audit` | 4 Desktop-only | Audit log browser — web (per-record activity is shown on mobile) | — |
| Security & compliance · `admin/security` | `security` | 4 Desktop-only | Administration — web | — |
| Backup & recovery · `admin/backup` | `exchange` | 4 Desktop-only | Backups — web | — |
| System settings · `admin/settings` | `settings` | 4 Desktop-only | System settings — web | — |

## 6. Screens that exist only in the app **[R]**

| Screen | Backed by | Note |
|---|---|---|
| Splash / start-up | `GET /app/config`, `GET /me`, `GET /catalog` | forced-update and maintenance states |
| Forced / optional update | `app.update_required`, `latest_version`, store URLs | — |
| Sign-in, forgot password | `POST /auth/token`, `POST /auth/forgot-password` | password setting stays on the web in v1 |
| Account: profile, language, theme, notification preferences, change password | `GET /me`, `PATCH /me/preferences`, `PUT /me/password` | mirrors the web `/account` page |
| **Signed-in devices** | `GET /me/devices`, `DELETE /me/devices/{id}` | endpoints exist; the web client does not use them — the app is their first consumer **[V]** |
| Push permission and settings | `POST` / `DELETE /me/push-devices` | — |
| Record deep link | push `data {type, id}` | — |
| Offline / error / empty states | — | — |

## 7. Field type → mobile widget **[R]**

Web behaviour is from `components/records/record-form.tsx:392-519` and `display.tsx:61-182` **[V]**.

| Type | Display | Input |
|---|---|---|
| `text` | text | single-line field (≤ 300) |
| `textarea` | own titled section, only when not empty | multi-line field (≤ 5000), expands |
| `email` / `phone` / `url` | tappable: mail / dial (+ WhatsApp for leads) / open link; always LTR | keyboard type per kind; LTR |
| `number` / `percent` / `rating` | number · progress bar · stars | numeric keyboard · slider or numeric · star picker |
| `money` | formatted amount + currency label | numeric keyboard with decimal |
| `date` / `time` / `datetime` | localised, Latin digits | native pickers |
| `boolean` | Yes / No | switch |
| `enum` | label (coloured chip for `priority`, `health`) | bottom-sheet single choice |
| `role` | role label | bottom-sheet single choice |
| `ref` | linked name (opens the record if viewable; muted + strike-through if deleted) | search sheet against `/options` |
| `file` | file chip → viewer | attach sheet (single) |
| `files` | gallery: image thumbnails, inline players, file rows | attach sheet (multi, ≤ 20, incl. voice notes) |
| `items` | lines table with server totals | line-items sub-screen |
| unknown type | plain text | read-only (forward compatibility) |

The `employee` field is hidden from the form when the account's access is `own`
(self-service — the server fills it), exactly as on the web (`record-form.tsx:166-169`).

## 8. Things the web does that the app should **not** copy

| Web behaviour **[V]** | Why not |
|---|---|
| Net pay computed in the browser (`record-sheet.tsx:287-312`) | A business formula on the client; ask the server for it (`MOBILE_API_REQUIREMENTS.md` G2) |
| Client mirror of allowed statuses (`record-form.tsx:41-61`) | Use `abilities.transitions`; keep at most the catalog-stated `transitions` |
| Hard-coded currency label and stage tones | Label from `/app/config` currency; tones in one app-side table |
| Category colours by regex on free text (calendar) | Fragile; use a neutral colour unless a category list is defined |
| No unsaved-changes warning in forms | Phones lose focus often; add a prompt |
| Boards loading 500 rows in one request | Page by stage instead |
| Quick-create, approvals and notifications hidden below 640 px in the web top bar | On the web, phone users lose these; in the app they are primary tabs |

## 9. Unresolved

- Which roles are the v1 audience (everyone, or field/creative/dev staff first)?
- Whether managers want dashboards in v1 or only approvals.
- Inbox, ads monitoring and AI runs on mobile — see `OPEN_QUESTIONS.md`.
- The web sets `Permissions-Policy: geolocation=()`, which disables the browser Geolocation API
  that `attendance-page.tsx` calls **[V header + V code, I conclusion]**: GPS check-in may
  effectively work only from the mobile app. Confirm how staff check in today.
