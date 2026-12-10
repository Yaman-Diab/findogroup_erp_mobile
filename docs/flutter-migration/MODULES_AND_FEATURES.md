# Modules and Features

> Phase 0 discovery document. Source commit inspected: `c788075` (2026-12-01) of
> `github.com/Moelnabawy8/findo-erp`. Paths are relative to that repository. Page and record-type
> tables were generated from `resources/erp/catalog.json`; workflow descriptions come from the
> controllers, hooks and React feature pages.
>
> Legend — **[V]** verified in source · **[I]** inferred · **[R]** recommendation · **[?]** unresolved.
> Unless marked otherwise, statements are **[V]**.

## 1. Verified inventory

| | Brief / README | Verified |
|---|---|---|
| Modules | 12 | **13** |
| Pages | 99 | **107** |
| Record types | 67 | **70** |
| Roles | — | **11** |

Pages per module: home 6 · sales 9 · clients 8 · projects 10 · engineering 9 · support 7 · am 6 ·
marketing 6 · finance 8 · hr 10 · comms 9 · ai 9 · admin 10.

How pages are rendered on the web (`resources/js/pages/module-page.tsx:84-155`):

| Renderer | Pages |
|---|---|
| Generic records page (table and/or board) | **69** — covering 61 record types |
| Custom components (14 page kinds) | **38** — dash 12, inbox 6, ads 5, calendar 3, costing 2, exchange 2, and one each: approvals, attendance, org, project, portal, flow, permissions, settings |

All 13 modules were inspected in source. None could be inspected on the live site behind sign-in
(no test account was provided).

## 2. Features shared by every module

| Feature | Behaviour | Source |
|---|---|---|
| Generic list | search, status / priority / project / date-range filters, sort, paging; table or kanban | `components/records/records-page.tsx`, `app/Erp/RecordQuery.php` |
| Record detail | workflow bar, warnings, field grid, line items, long text, related records, comments, activity | `components/records/record-sheet.tsx`, `RecordService::detail` |
| Create / edit | catalog-driven form, optimistic locking (`lock_version`, 409) | `record-form.tsx`, `RecordService::save` |
| Workflow | staged transitions on 7 types; approvals on 19 types with the four-eyes rule; 7 types frozen once approved | catalog flags, `RecordService` |
| Comments | on 16 types; notifies the record owner | `RecordService::comment` |
| Attachments | private files; single (`file`) or up to 20 (`files`) incl. voice notes | `AttachmentController`, `attachments-input.tsx` |
| Notifications | in-app + email + push for assignment, approval needed, decision, comment, overdue | `app/Erp/Notifier.php`, `SendPush` |
| Audit | every create, update, delete, transition, decision, export, sign-in and setting change | `app/Erp/Audit.php` |
| Search | global record search (`GET /search`), command palette | `WorkspaceController::search` |
| Bookmarks | "Pin to my desk" | `POST /bookmarks/toggle` |
| CSV export | per list, permission-gated, formula-safe | `RecordController::export` |
| Print | 5 printable types via the browser | `record-sheet.tsx` |
| Languages / themes | Arabic RTL (default) and English LTR; light, dark, system | `lib/i18n.ts`, `lib/ui-store.ts` |

Exact rules, permissions and the approval model: `PERMISSIONS_AND_BUSINESS_RULES.md`.
Endpoint contracts: `API_REFERENCE.md`. Mobile treatment of each page: `MOBILE_FEATURE_MAPPING.md`.

## 3. Workspace (مساحة العمل) — `home`

**Purpose.** The personal workspace every account has: role-based dashboard, own tasks, calendar, approvals inbox, notifications and files.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** Every role (view, create, edit, delete by default). The module is always visible (`home` bypasses the module check).

**Pages (6).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/home/overview` | My dashboard / لوحتي | `dash` | Dashboard page |
| `/home/tasks` | My tasks / مهامي | `tasks` | Generic records (`tasks`) |
| `/home/calendar` | My calendar / تقويمي | `calendar` | Calendar page |
| `/home/approvals` | My approvals / موافقاتي | `approvals` | Approvals page |
| `/home/notifications` | Notifications / الإشعارات | `notifications` | Generic records (`notifications`) |
| `/home/files` | My files / ملفاتي | `files` | Generic records (`files`) |

**Record types owned by the module (4).** `calendar` · `files` · `notifications` · `folders`

**Relationships.** References out to: `employees`, `projects`. Referenced by other modules' types: —.

**Main workflows.**

- Open the desk → pick up assigned work → change status / comment / attach
- Review and decide pending approvals (four-eyes rule)
- Read notifications and jump to the target record
- Keep personal calendar events (private to creator and owner)
- Upload files into folders

**API dependencies.** `GET /home`, `/counts`, `/search`, `/approvals`, `/calendar`, `POST /bookmarks/toggle`, `POST /assistant`, `POST /notifications/read-all`, `GET /dashboards/{workspace|ceo|pm|sales|am}`, generic records for `tasks`, `calendar`, `notifications`, `files`, `folders`.

**Special rules.** Notifications are always own-only and only their read state can change. Calendar events are personal under record scoping. Files and folders are narrowed to their owner for developer, QA, sales, designer and motion roles. The home dashboard section is chosen by role on the client (`module-page.tsx:40-42`).

**Dashboards.** `home/overview` — section by role: super/ceo → `ceo`; pm → `pm`; sales roles → `sales`; account/media buyer → `am`; everyone else → `workspace`.

## 4. Sales & CRM (المبيعات) — `sales`

**Purpose.** CRM: leads, contacts, opportunities and pipeline, quotations, the service price list and follow-up activities.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO and Sales Manager: all actions. Sales Executive: view/create/edit, narrowed to their own leads, deals and activities.

**Pages (9).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/sales/overview` | Sales dashboard / لوحة المبيعات | `dash` | Dashboard page |
| `/sales/leads` | Leads / العملاء المحتملون | `leads` | Generic records (`leads`) |
| `/sales/contacts` | Contacts & companies / جهات الاتصال والشركات | `contacts` | Generic records (`contacts`) |
| `/sales/opportunities` | Opportunities / الفرص | `deals` | Generic records (`deals`) |
| `/sales/pipeline` | Sales pipeline / مسار المبيعات | `board:deals` | Generic records, board only (`deals`) |
| `/sales/proposals` | Quotations & proposals / العروض والأسعار | `proposals` | Generic records (`proposals`) |
| `/sales/services` | Services & prices / الخدمات والأسعار | `services` | Generic records (`services`) |
| `/sales/activities` | Sales activities / أنشطة المبيعات | `activities` | Generic records (`activities`) |
| `/sales/analytics` | Sales analytics / تحليلات المبيعات | `dash` | Dashboard page |

**Record types owned by the module (6).** `leads` (staged, comments) · `contacts` · `deals` (staged, comments) · `proposals` (approval, comments) · `services` · `activities`

**Relationships.** References out to: `employees`, `campaigns`, `clients`. Referenced by other modules' types: —.

**Main workflows.**

- Lead intake (manual, import, or Meta lead forms) → qualification through the 7 `deals` stages
- Opportunity from a lead → staged pipeline to Won/Lost
- Quotation with line items → approval → versions kept on re-approval
- Follow-up activities with due dates (overdue reminders)

**API dependencies.** Generic records for `leads`, `contacts`, `deals`, `proposals`, `services`, `activities`; `GET /dashboards/sales`.

**Special rules.** Lead email uniqueness; deal probability follows the stage; proposals keep versions; `deals.lead` and `deals.amount` are required. Details: `PERMISSIONS_AND_BUSINESS_RULES.md`.

**Dashboards.** `sales/overview` and `sales/analytics` request the same server section (`sales`).

## 5. Clients & contracts (العملاء والعقود) — `clients`

**Purpose.** Client accounts and everything contractual around them: contracts, scope, onboarding, account health, renewals and change requests.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO: all. Sales Manager: view/create/edit/approve/export. PM, Sales Executive, Account Manager: view/create/edit. Media Buyer: view. (Account roles reach clients through the `am` section.)

**Pages (8).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/clients/accounts` | Client accounts / حسابات العملاء | `clients` | Generic records (`clients`) |
| `/clients/contracts` | Contracts / العقود | `contracts` | Generic records (`contracts`) |
| `/clients/scope` | Scope of work / نطاق العمل | `requirements` | Generic records (`requirements`) |
| `/clients/onboarding` | Client onboarding / تهيئة العملاء | `onboarding` | Generic records (`onboarding`) |
| `/clients/success` | Customer success / نجاح العملاء | `health` | Generic records (`health`) |
| `/clients/renewals` | Renewals & upselling / التجديد والتوسعة | `renewals` | Generic records (`renewals`) |
| `/clients/changes` | Change requests / طلبات التغيير | `changes` | Generic records (`changes`) |
| `/clients/portal` | Client portal / معاينة بوابة العميل | `portal` | Client portal preview |

**Record types owned by the module (6).** `clients` (comments) · `contracts` (approval, comments) · `onboarding` · `health` · `renewals` · `changes` (staged, approval, comments)

**Relationships.** References out to: `employees`, `projects`. Referenced by other modules' types: `projects`, `contacts`, `deals`, `proposals`, `acceptance`, `tickets`, `maintenance`, `feedback`, `campaigns`, `creative`, `videos`, `invoices`, `conversations`.

**Main workflows.**

- Create client → contract (approval) → project
- Change request: Requested → Impact analysis → Quoted (pending) → Approved → In progress → Delivered → Closed
- Renewals pipeline; health checks; onboarding checklists

**API dependencies.** Generic records for `clients`, `contracts`, `requirements`, `onboarding`, `health`, `renewals`, `changes`; `GET /insights/portal/{client}`.

**Special rules.** Contract / project / client consistency is enforced by hooks. `clients/portal` is an internal preview only — nothing is published to clients.

**Dashboards.** None of its own.

## 6. Projects & delivery (المشاريع والتسليم) — `projects`

**Purpose.** Project delivery: portfolio, the project workspace, requirements, tasks and sprints, deliverables, resource allocation, timesheets, risks, client acceptance and profitability.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO and PM: all. Developer: view/create/edit (own tasks). QA: view/edit (own tasks). Sales Manager: view. Timesheets are self-service for everyone.

**Pages (10).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/projects/overview` | Project portfolio / محفظة المشاريع | `dash` | Dashboard page |
| `/projects/details` | Project details / مساحة المشروع | `project` | Project workspace |
| `/projects/requirements` | Requirements & scope / المتطلبات والنطاق | `requirements` | Generic records (`requirements`) |
| `/projects/tasks` | Tasks & sprints / المهام والسبرنت | `tasks` | Generic records (`tasks`) |
| `/projects/milestones` | Milestones & deliverables / المراحل والتسليمات | `milestones` | Generic records (`milestones`) |
| `/projects/resources` | Resource planning / تخطيط الموارد | `allocations` | Generic records (`allocations`) |
| `/projects/timesheets` | Timesheets / ساعات العمل | `timesheets` | Generic records (`timesheets`) |
| `/projects/risks` | Risks & issues / المخاطر والمعوقات | `risks` | Generic records (`risks`) |
| `/projects/acceptance` | Client acceptance / قبول العميل | `acceptance` | Generic records (`acceptance`) |
| `/projects/profit` | Project profitability / ربحية المشاريع | `costing` | Costing page |

**Record types owned by the module (9).** `projects` (comments) · `tasks` (staged, comments) · `sprints` · `requirements` (approval, comments) · `milestones` (approval, comments) · `allocations` · `timesheets` (approval, frozen, self-service) · `risks` (comments) · `acceptance` (approval)

**Relationships.** References out to: `clients`, `contracts`, `employees`. Referenced by other modules' types: `changes`, `repos`, `qa`, `builds`, `releases`, `environments`, `incidents`, `docs`, `tickets`, `invoices`, `expenses`, `budgets`, `ledger`, `calendar`, `files`, `folders`.

**Main workflows.**

- Project (requires client, contract, owner, dates, amount) → sprints → tasks (Not started → In progress → Completed)
- Task assignment notifies the owner (in-app, email, push)
- Timesheet entry (self-service) → approval → frozen
- Milestone / acceptance approvals
- Resource allocation with capacity view; costing and profitability

**API dependencies.** Generic records for `projects`, `tasks`, `sprints`, `requirements`, `milestones`, `allocations`, `timesheets`, `risks`, `acceptance`; `GET /insights/project/{id}`, `/insights/capacity`, `/insights/costing`; `GET /dashboards/{projects|pm}`.

**Special rules.** Developers and testers only see tasks they own, reported or created, and always file timesheets for themselves. PMs see every project. Costing is visible only with finance view or project approval rights.

**Dashboards.** `projects/overview`; the PM home dashboard has its own shape (projects and tasks tables).

## 7. Engineering & IT (الهندسة والتقنية) — `engineering`

**Purpose.** Engineering operations: repositories, the development workflow board, QA records, CI/CD pipelines, releases, environments, incidents and technical documentation.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO and PM: all. Developer and QA: view/create/edit.

**Pages (9).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/engineering/overview` | Engineering dashboard / لوحة الهندسة | `dash` | Dashboard page |
| `/engineering/repos` | Repositories / المستودعات | `repos` | Generic records (`repos`) |
| `/engineering/workflow` | Development workflow / مسار التطوير | `board:tasks` | Generic records, board only (`tasks`) |
| `/engineering/qa` | QA & testing / الجودة والاختبارات | `qa` | Generic records (`qa`) |
| `/engineering/builds` | CI/CD pipelines / خطوط CI/CD | `builds` | Generic records (`builds`) |
| `/engineering/releases` | Deployments & releases / النشر والإصدارات | `releases` | Generic records (`releases`) |
| `/engineering/environments` | Environments / البيئات | `environments` | Generic records (`environments`) |
| `/engineering/incidents` | Incidents / الحوادث التقنية | `incidents` | Generic records (`incidents`) |
| `/engineering/docs` | Technical documentation / التوثيق التقني | `docs` | Generic records (`docs`) |

**Record types owned by the module (7).** `repos` · `qa` · `builds` · `releases` · `environments` · `incidents` (comments) · `docs`

**Relationships.** References out to: `projects`, `employees`, `tasks`. Referenced by other modules' types: —.

**Main workflows.**

- Development workflow = the `tasks` entity as a board
- QA records and releases tracked with the `release` stage set
- Incident assignment notifies the owner

**API dependencies.** Generic records for `repos`, `qa`, `builds`, `releases`, `environments`, `incidents`, `docs`, `tasks`; `GET /dashboards/engineering`.

**Special rules.** Mostly plain records; no CI/CD integration exists — builds and releases are entered manually **[I]**.

**Dashboards.** `engineering/overview`.

## 8. Service desk (الدعم الفني) — `support`

**Purpose.** Service desk: tickets, SLA policies, escalations, maintenance contracts, knowledge base and customer feedback.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO: all. PM: view/create/edit/export. QA: view/create/edit. Developer: view/edit.

**Pages (7).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/support/overview` | Support dashboard / لوحة الدعم | `dash` | Dashboard page |
| `/support/tickets` | Tickets / التذاكر | `tickets` | Generic records (`tickets`) |
| `/support/sla` | SLA management / اتفاقيات الخدمة | `sla` | Generic records (`sla`) |
| `/support/escalations` | Escalations / التصعيدات | `escalations` | Generic records (`escalations`) |
| `/support/maintenance` | Maintenance contracts / عقود الصيانة | `maintenance` | Generic records (`maintenance`) |
| `/support/knowledge` | Knowledge base / قاعدة المعرفة | `articles` | Generic records (`articles`) |
| `/support/feedback` | Customer feedback / آراء العملاء | `feedback` | Generic records (`feedback`) |

**Record types owned by the module (6).** `tickets` (staged, comments) · `sla` · `escalations` · `maintenance` (approval) · `articles` · `feedback`

**Relationships.** References out to: `clients`, `projects`, `employees`, `contracts`. Referenced by other modules' types: —.

**Main workflows.**

- Ticket: Open → Assigned → In progress → Waiting for client / Resolved → Closed (re-open to Open)
- Escalation assignment notifies the owner
- Maintenance contract approval

**API dependencies.** Generic records for `tickets`, `sla`, `escalations`, `maintenance`, `articles`, `feedback`; `GET /dashboards/support`.

**Special rules.** SLA policies are reference data: no automatic SLA timers or escalation exist in server code. Overdue tickets get a daily reminder.

**Dashboards.** `support/overview`.

## 9. Client accounts (إدارة الحسابات) — `am`

**Purpose.** Account management for social-media clients: the AM dashboard and content calendar, clients, graphic-design and video requests and their approval.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO: all. Account Manager: view/create/edit/delete/approve/export. Designer and Motion Designer: view/create/edit, narrowed to requests assigned to them. Media Buyer: view/export.

**Pages (6).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/am/overview` | AM dashboard / لوحة AM | `dash` (requires `clients`) | Dashboard page |
| `/am/calendar` | AM calendar / تقويم AM | `calendar` (requires `clients`) | Calendar page |
| `/am/clients` | Clients / العملاء | `clients` | Generic records (`clients`) |
| `/am/design` | Graphic design / التصميم الجرافيكي | `creative` | Generic records (`creative`) |
| `/am/motion` | Motion & video / الموشن والفيديو | `videos` | Generic records (`videos`) |
| `/am/approvals` | Creative approvals / موافقات الإبداع | `creativeApprovals` | Generic records (`creative`, status preset 2,3) |

**Record types owned by the module (2).** `creative` (staged, approval, comments) · `videos` (staged, approval, comments)

**Relationships.** References out to: `clients`, `campaigns`, `employees`. Referenced by other modules' types: —.

**Main workflows.**

- Account manager creates a design/video request and assigns a designer (notification)
- Designer: Not started → In progress → In review (pending approval)
- The **requester** approves (→ Completed) or rejects (→ back to In progress); the person who did the work can never decide
- Attachments (≤ 20 incl. voice notes) and a link to the work on the company drive

**API dependencies.** Generic records for `creative`, `videos`, `clients`; `GET /calendar?scope=marketing`; `GET /dashboards/am`; `GET /home?collection=requests`.

**Special rules.** `requesterApproves` inverts the usual four-eyes exclusion. `am/approvals` is the generic list with a fixed status preset (In review, Completed).

**Dashboards.** `am/overview` (requires `clients` view).

## 10. Marketing (التسويق) — `marketing`

**Purpose.** Paid advertising per platform (Meta, TikTok, Google, Snapchat, LinkedIn) with CRM attribution, and budget increase requests.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO and Account Manager: all. Media Buyer: view/create/edit/export. Sales Manager: view.

**Pages (6).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/marketing/meta` | Meta campaigns / حملات ميتا | `ads` (requires `campaigns`) | Ads page |
| `/marketing/tiktok` | TikTok campaigns / حملات تيك توك | `ads` (requires `campaigns`) | Ads page |
| `/marketing/google` | Google campaigns / حملات جوجل | `ads` (requires `campaigns`) | Ads page |
| `/marketing/snap` | Snapchat campaigns / حملات سناب | `ads` (requires `campaigns`) | Ads page |
| `/marketing/linkedin` | LinkedIn campaigns / حملات لينكدإن | `ads` (requires `campaigns`) | Ads page |
| `/marketing/budgets` | Budget requests / طلبات زيادة الميزانية | `budgetChanges` | Generic records (`budgetChanges`) |

**Record types owned by the module (3).** `campaigns` · `channels` · `budgetChanges` (approval, frozen, comments)

**Relationships.** References out to: `clients`, `employees`. Referenced by other modules' types: `leads`, `creative`, `videos`.

**Main workflows.**

- Connect an ad account (Meta: server token; TikTok/LinkedIn: browser OAuth)
- Sync campaigns and insights; view KPIs, funnel and CRM results
- Create campaigns with multi-step builders
- Pause/resume; change budget — increases above the configured limit become a `budgetChanges` approval

**API dependencies.** `/ads/*` (15 routes), web OAuth routes, generic records for `campaigns`, `channels`, `budgetChanges`.

**Special rules.** Only Meta, TikTok and LinkedIn are implemented on the server; the Google and Snapchat pages show "coming soon". Ad money uses the ad account currency, not always EGP.

**Dashboards.** The five platform pages are themselves dashboards.

## 11. Finance & accounting (المالية والمحاسبة) — `finance`

**Purpose.** Finance and accounting: invoices and collections, expenses, project costing, budgets, journal entries and financial dashboards.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO: all. Sales Manager: view. Expenses are self-service for everyone.

**Pages (8).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/finance/overview` | Financial dashboard / لوحة المالية | `dash` | Dashboard page |
| `/finance/invoices` | Invoices / الفواتير | `invoices` | Generic records (`invoices`) |
| `/finance/payments` | Payments & collections / المدفوعات والتحصيل | `payments` | Generic records (`payments`) |
| `/finance/expenses` | Expenses / المصروفات | `expenses` | Generic records (`expenses`) |
| `/finance/costing` | Project costing / تكلفة المشاريع | `costing` | Costing page |
| `/finance/budgets` | Budgets / الميزانيات | `budgets` | Generic records (`budgets`) |
| `/finance/ledger` | Accounts & ledger / الحسابات ودفتر الأستاذ | `ledger` | Generic records (`ledger`) |
| `/finance/reports` | Financial reports / التقارير المالية | `dash` | Dashboard page |

**Record types owned by the module (5).** `invoices` · `payments` · `expenses` (approval, frozen, self-service) · `budgets` (approval, frozen) · `ledger` (approval, frozen)

**Relationships.** References out to: `clients`, `projects`. Referenced by other modules' types: —.

**Main workflows.**

- Invoice with line items: Draft → Issued → Partially paid → Paid (paid states are derived from payments)
- Payment against an issued invoice
- Expense claim (self-service) → approval → frozen
- Budgets and journal entries → approval → frozen

**API dependencies.** Generic records for `invoices`, `payments`, `expenses`, `budgets`, `ledger`; `GET /insights/costing`; `GET /dashboards/finance`.

**Special rules.** Totals, paid and outstanding are computed by the server. Approved expenses, budgets and journal entries are frozen; only an approver may return one to pending.

**Dashboards.** `finance/overview` and `finance/reports` request the same server section (`finance`).

## 12. HR & people (الموارد البشرية) — `hr`

**Purpose.** People: employee directory, org chart, attendance, leave, payroll, recruitment, performance reviews, training and employee assets.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO: all (and Super Admin). Everyone else has no HR module access but: punches their own attendance, files their own leave (self-service) and reads their own approved payslips.

**Pages (10).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/hr/overview` | HR dashboard / لوحة الموارد البشرية | `dash` | Dashboard page |
| `/hr/employees` | Employees / الموظفون | `employees` | Generic records (`employees`) |
| `/hr/org` | Organization chart / الهيكل التنظيمي | `org` | Org chart page |
| `/hr/attendance` | Attendance / الحضور والانصراف | `attendance` | Attendance page (+ generic list) |
| `/hr/leave` | Leaves & holidays / الإجازات والعطلات | `leave` | Generic records (`leave`) |
| `/hr/payroll` | Payroll / الرواتب | `payroll` | Generic records (`payroll`) |
| `/hr/recruitment` | Recruitment / التوظيف | `recruitment` | Generic records (`recruitment`) |
| `/hr/reviews` | Performance reviews / مراجعات الأداء | `reviews` | Generic records (`reviews`) |
| `/hr/training` | Training & skills / التدريب والمهارات | `training` | Generic records (`training`) |
| `/hr/assets` | Employee assets / عُهد الموظفين | `assets` | Generic records (`assets`) |

**Record types owned by the module (8).** `employees` · `attendance` · `leave` (approval, frozen, self-service) · `payroll` (approval, frozen) · `recruitment` · `reviews` (approval) · `training` · `assets`

**Relationships.** References out to: —. Referenced by other modules' types: `clients`, `projects`, `tasks`, `sprints`, `leads`, `deals`, `activities`, `requirements`, `onboarding`, `health`, `renewals`, `changes`, `milestones`, `allocations`, `timesheets`, `risks`, `repos`, `qa`, `builds`, `releases`, `environments`, `incidents`, `docs`, `tickets`, `escalations`, `articles`, `campaigns`, `creative`, `videos`, `calendar`, `files`, `conversations`, `messages`, `agents`, `workspaces`, `flows`, `knowledge`, `integrations`, `governance`, `branches`, `users`, `security`, `notifications`, `folders`.

**Main workflows.**

- Check-in / check-out on server time with optional office-network and GPS geofence rules
- Leave request → working days counted → balance and overlap checks → approval → balance deducted → frozen
- Payroll entry per employee and period → approval → frozen; attendance penalties/rewards from the points system
- HR board (who is in today), attendance points and manual adjustments

**API dependencies.** `/attendance/today`, `/attendance/punch`, `/attendance/board`, `/attendance/points[/{employee}]`, `/attendance/adjustments`, `GET /insights/org`, generic records for `employees`, `attendance`, `leave`, `payroll`, `recruitment`, `reviews`, `training`, `assets`; `GET /dashboards/hr`.

**Special rules.** Payroll is restricted to Super Admin and CEO; nothing references payroll so it never appears in a picker. Leave policy and attendance points are configured in settings and `config/erp.php`.

**Dashboards.** `hr/overview`.

## 13. Communications (الاتصالات) — `comms`

**Purpose.** Communications: the unified inbox (WhatsApp, Messenger, Facebook comments, Instagram Direct, email), meetings, message templates and message logs.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO and Sales Manager: all. PM and Sales Executive: view/create/edit.

**Pages (9).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/comms/inbox` | Unified inbox / صندوق الوارد الموحد | `inbox` | Inbox page |
| `/comms/whatsapp` | WhatsApp / واتساب | `inbox` | Inbox page |
| `/comms/messenger` | Messenger / ماسنجر | `inbox` | Inbox page |
| `/comms/facebook` | Facebook comments / تعليقات فيسبوك | `inbox` | Inbox page |
| `/comms/instagram` | Instagram Direct / رسائل إنستجرام | `inbox` | Inbox page |
| `/comms/email` | Email / البريد الإلكتروني | `inbox` | Inbox page |
| `/comms/meetings` | Meetings & calls / الاجتماعات والمكالمات | `calendar` | Calendar page |
| `/comms/templates` | Templates / القوالب | `templates` | Generic records (`templates`) |
| `/comms/logs` | Communication logs / سجلات التواصل | `messages` | Generic records (`messages`) |

**Record types owned by the module (3).** `conversations` · `messages` · `templates`

**Relationships.** References out to: `clients`, `employees`. Referenced by other modules' types: —.

**Main workflows.**

- Inbound provider webhooks create conversations and messages
- Agent replies from the thread (delivery through the provider, or "log" mode)
- Internal notes; link a conversation to a client and tickets

**API dependencies.** `/inbox/threads`, `/inbox/threads/{id}`, `/inbox/threads/{id}/messages`, provider webhooks, generic records for `conversations`, `messages`, `templates`; `GET /calendar?scope=comms`.

**Special rules.** No realtime channel: the web polls (list 60 s, open thread 30 s). Sending answers 201 even when delivery fails — check `delivery.status`. Inbound messages create no notification.

**Dashboards.** None.

## 14. AI operations (عمليات الذكاء الاصطناعي) — `ai`

**Purpose.** AI operations: agents, agent workspaces, workflow graphs, knowledge sources, integrations, run logs, usage and governance policies.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** CEO: all. PM: view.

**Pages (9).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/ai/overview` | AI dashboard / لوحة الذكاء الاصطناعي | `dash` | Dashboard page |
| `/ai/agents` | AI agents / الوكلاء | `agents` | Generic records (`agents`) |
| `/ai/workspaces` | Agent workspaces / مساحات الوكلاء | `workspaces` | Generic records (`workspaces`) |
| `/ai/flows` | AI workflows / التدفقات | `flow` | Flow editor |
| `/ai/knowledge` | Knowledge bases / قواعد المعرفة | `knowledge` | Generic records (`knowledge`) |
| `/ai/tools` | Tools & integrations / الأدوات والتكاملات | `integrations` | Generic records (`integrations`) |
| `/ai/logs` | Execution logs / سجل التنفيذ | `runs` | Generic records (`runs`) |
| `/ai/usage` | Usage & costs / الاستخدام والتكاليف | `dash` | Dashboard page |
| `/ai/governance` | AI governance / حوكمة الذكاء الاصطناعي | `governance` | Generic records (`governance`) |

**Record types owned by the module (6).** `agents` · `workspaces` · `flows` · `knowledge` · `runs` (approval) · `governance` (approval)

**Relationships.** References out to: `employees`. Referenced by other modules' types: —.

**Main workflows.**

- Design a workflow graph (trigger, agent, action, condition, approval nodes)
- Run a workflow (queued job) and follow its steps
- Approval nodes pause the run until someone approves

**API dependencies.** `PUT /workflows/{id}/graph`, `POST /workflows/{id}/runs`, generic records for `agents`, `workspaces`, `flows`, `knowledge`, `integrations`, `runs`, `governance`; `GET /dashboards/ai`.

**Special rules.** The AI driver is `simulated` by default (no model is called); `anthropic` is the alternative. Entity labels for integrations and runs still say "Simulated".

**Dashboards.** `ai/overview` and `ai/usage` request the same server section (`ai`).

## 15. Admin & settings (الإدارة والإعدادات) — `admin`

**Purpose.** Administration: company and branches, users and roles, the permission matrix, workspaces, integrations, data import/export, audit log, security controls, backups and system settings.

**Default access [V — `Permissions::defaults()`; the live matrix is editable].** Super Admin; the CEO has the module by default. Several endpoints are Super-Admin-only regardless of the matrix.

**Pages (10).**

| Route | Label (en / ar) | `kind` | Renderer |
|---|---|---|---|
| `/admin/company` | Company & branches / الشركة والفروع | `branches` | Generic records (`branches`) |
| `/admin/users` | Users & roles / المستخدمون والأدوار | `users` | Generic records (`users`) |
| `/admin/permissions` | Permissions / الصلاحيات | `permissions` | Permissions matrix |
| `/admin/workspaces` | Workspaces / مساحات العمل | `workspaces` | Generic records (`workspaces`) |
| `/admin/integrations` | Integrations / التكاملات | `integrations` | Generic records (`integrations`) |
| `/admin/exchange` | Data import / export / استيراد وتصدير | `exchange` | Import / export / backups |
| `/admin/audit` | Audit logs / سجل التدقيق | `audit` | Generic records (`audit`) |
| `/admin/security` | Security & compliance / الأمان والامتثال | `security` | Generic records (`security`) |
| `/admin/backup` | Backup & recovery / النسخ والاستعادة | `exchange` | Import / export / backups |
| `/admin/settings` | System settings / إعدادات النظام | `settings` | Settings page |

**Record types owned by the module (5).** `integrations` · `branches` · `users` · `security` · `audit`

**Relationships.** References out to: `employees`. Referenced by other modules' types: —.

**Main workflows.**

- Invite users (activation link valid 7 days) and assign roles
- Edit the role × module × action matrix
- Import spreadsheets or Jira exports; export everything
- Review the audit log; create and download backups; change settings (attendance, points, files, mobile app versions)

**API dependencies.** `/admin/*` (14 routes), generic records for `branches`, `users`, `workspaces`, `integrations`, `audit`, `security`.

**Special rules.** The audit entity is read-only. The last sign-in role of a user and their account status drive access immediately (suspended → 401).

**Dashboards.** None.

## 16. Cross-module relationships

- **Employees** are the hub: 55 reference fields point at `employees` (owners, assignees, managers).
  A user account is linked to at most one employee; that link is "me" everywhere.
- **Clients → contracts → projects → tasks / sprints / milestones / timesheets / invoices** is the
  delivery spine; **leads → deals → proposals** is the sales spine and joins it at `clients`.
- **Campaigns** connect marketing to sales (`leads.campaign`) and to account management
  (`creative.campaign`, `videos.campaign`).
- **Approvals, notifications, comments, attachments, audit** cut across all modules.

## 17. Reports and dashboards

`GET /dashboards/{section}` accepts twelve sections (`DashboardController::SECTIONS`): `workspace`,
`ceo`, `pm`, `sales`, `projects`, `engineering`, `support`, `am`, `marketing`, `finance`, `hr`,
`ai`. They serve the twelve `dash` pages; the page key is ignored, so three pairs of pages show the
same data, and `marketing` has no `dash` page that requests it. Titles, KPI labels, icons and target routes
come from the server. Analytical views outside dashboards: project insight, costing, capacity,
client portal preview, org chart, attendance board and points, ads overviews. Shapes:
`API_REFERENCE.md`.

## 18. Discrepancies noted while mapping features

| # | Finding | Evidence |
|---|---|---|
| F1 | README counts are outdated (12 / 99 / 67). | catalog |
| F2 | Google and Snapchat campaign pages exist in navigation but the server supports only Meta, TikTok and LinkedIn. | `app/Erp/Ads/*`, `features/marketing/ads-page.tsx` |
| F3 | "Client portal" is an internal preview, not a client-facing portal. | `features/clients/portal-page.tsx:142-150` |
| F4 | Entity labels still say "Simulated integrations" / "Simulated runs" although a real AI driver can be configured. | catalog `integrations`, `runs`; `config/erp.php:43-52` |
| F5 | SLA policies and escalations are plain records; no SLA automation exists. | `app/Erp/Hooks/TicketHooks.php` and absence of SLA logic |
| F6 | The web top bar hides quick-create, approvals and notifications below 640 px, so phone users of the web app lose them. | `components/layout/topbar.tsx:130,145,149` |
| F7 | Generic tables have no phone layout (min width 720 px, horizontal scroll). | `components/records/record-table.tsx:71-72` |
| F8 | The devices list and push registration endpoints have no web UI; the mobile app is their first consumer. | `routes/api.php:49-52`; no caller in `resources/js` |
