# MODULES — 4 modules, 33 screens → API

Source of the menu: screenshots of the web sidebar. The real module→entity grouping comes from GET /catalog at runtime; the grouping
below is our mapping. Arabic labels are placeholders (to be replaced by catalog labels later).
Legend: **G** = built with the generic record engine, **C** = custom screen, **N** = no API endpoint (computed/mock, ASSUMPTION).

## 1. Workspace / مساحة العمل (icon: home)
| Screen (en / ar) | API | Kind | Notes |
|---|---|---|---|
| My dashboard / لوحتي | GET /home?collection=projects\|tasks\|approvals\|requests, GET /counts | C | /home response shape undocumented → mock + ASSUMPTION |
| My tasks / مهامي | records/tasks?mine=true, /transition | G+C | grouped by due date, quick stage move |
| My calendar / تقويمي | GET /calendar?from&to, records/calendar | C | /calendar shape undocumented → mock + ASSUMPTION |
| My approvals / موافقاتي | GET /approvals, POST …/decision | C | decision body {decision, note} |
| Notifications / الإشعارات | records/notifications, POST /notifications/read-all | G+C | stage 0 unread, 1 read; PATCH needs lock_version |
| My files / ملفاتي | records/files, /attachments | G+C | project, link, attachment |
Global: GET /search (header search), GET /counts badges.

## 2. Sales & CRM / المبيعات وCRM (icon: trending up)
| Screen | API | Kind | Notes |
|---|---|---|---|
| Sales dashboard / لوحة المبيعات | none | N | computed from leads/deals/activities |
| Leads / العملاء المحتملون | records/leads (+activities) | G+C | channel 0-4, stages 0-6 |
| Contacts & companies / جهات الاتصال والشركات | records/contacts + records/clients | G+C | two tabs |
| Opportunities / الفرص | records/deals | G+C | amount, probability |
| Sales pipeline / مسار المبيعات | leads & deals by status, /transition | C | kanban stages 0-6 |
| Quotations & proposals / العروض والمقترحات | records/proposals | G+C | items[{name,qty,price}], approval |
| Services & prices / الخدمات والأسعار | records/services | G | category, price, unit |
| Sales activities / أنشطة المبيعات | records/activities | G | lead, channel, due |
| Sales analytics / تحليلات المبيعات | none | N | charts computed client-side |

## 3. Clients & contracts / العملاء والعقود (icon: handshake)
| Screen | API | Kind | Notes |
|---|---|---|---|
| Client accounts / حسابات العملاء | records/clients | G+C | health stages; client 360 detail |
| Contracts / العقود | records/contracts | G+C | approval stages, dates, amount, schedule |
| Scope of work / نطاق العمل | records/requirements (ASSUMPTION) | G+C | **unconfirmed mapping**: requirements grouped by client's projects |
| Client onboarding / استقبال العملاء | records/onboarding | G | |
| Customer success / نجاح العملاء | records/health | G+C | same 3 stages as clients |
| Renewals & upselling / التجديدات والبيع الإضافي | records/renewals | G+C | pipeline stages 0-6 |
| Change requests / طلبات التغيير | records/changes | G+C | original, impact, days, amount |
| Client portal / بوابة العميل | none | N | not available in the app (info screen) |

## 4. Projects & delivery / المشاريع والتسليم (icon: folder with bars)
| Screen | API | Kind | Notes |
|---|---|---|---|
| Project portfolio / محفظة المشاريع | records/projects | G+C | progress %, 5 stages |
| Project details / تفاصيل المشروع | records/projects/{id} (+related) | C | project picker → tabs hub |
| Requirements & scope / المتطلبات والنطاق | records/requirements | G+C | priority 0-3, approval |
| Tasks & sprints / المهام والسبرنتات | records/tasks + records/sprints | C | board + sprints |
| Milestones & deliverables / المراحل والمخرجات | records/milestones | G+C | approval |
| Resource planning / تخطيط الموارد | records/allocations (+employees) | C | allocation %, hours |
| Timesheets / سجلات الساعات | records/timesheets | C | approval |
| Risks & issues / المخاطر والمشكلات | records/risks | G+C | no separate "issues" entity |
| Client acceptance / قبول العميل | records/acceptance | G+C | approval |
| Project profitability / ربحية المشروع | none | N | revenue vs timesheet cost (ASSUMPTION) |

## Out of scope for this app (do not build)
`workspaces` entity (not the Workspace menu), finance/HR/marketing/support/ops entities, auth screens (login, reset) — a later phase.
