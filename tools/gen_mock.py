#!/usr/bin/env python3
"""Generate deterministic offline ERP records from the local API metadata."""

import json
import random
import re
from datetime import date, datetime, time, timedelta, timezone

from api_entity import ROOT, ftype, load


SEED = 20261208
TODAY = date(2026, 12, 8)
OUTPUT = ROOT / "assets/mock"
BASE32 = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
MOCK_EMPLOYEE_IDS = {
    "pm": "01KD0000000000000000000001",
    "sales_manager": "01KD0000000000000000000002",
    "developer": "01KD0000000000000000000003",
}
COUNTS = {
    "employees": 15, "campaigns": 6, "clients": 18, "contacts": 30,
    "leads": 40, "deals": 30, "proposals": 20, "services": 14,
    "activities": 40, "contracts": 16, "requirements": 30,
    "onboarding": 10, "health": 18, "renewals": 12, "changes": 14,
    "projects": 14, "sprints": 12, "tasks": 90, "milestones": 30,
    "allocations": 30, "timesheets": 80, "risks": 24, "acceptance": 16,
    "calendar": 30, "notifications": 25, "files": 24,
}
PREFIX = {
    "employees": "EMP", "campaigns": "CM", "clients": "CL", "contacts": "CT",
    "leads": "LD", "deals": "DL", "proposals": "PRP", "services": "SRV",
    "activities": "ACT", "contracts": "CTR", "requirements": "REQ",
    "onboarding": "ONB", "health": "HLT", "renewals": "RNW", "changes": "CHG",
    "projects": "PRJ", "sprints": "SPR", "tasks": "TSK", "milestones": "MLS",
    "allocations": "ALC", "timesheets": "TMS", "risks": "RSK", "acceptance": "ACC",
    "calendar": "EVT", "notifications": "NTF", "files": "FIL",
}
SYSTEM = {
    "id", "code", "name", "status", "lock_version",
    "created_by", "created_at", "updated_at",
}


def properties(spec, key):
    return spec["components"]["schemas"][f"Record_{key}"]["properties"]


def required_fields(spec, key):
    return spec["components"]["schemas"].get(f"Input_{key}", {}).get("required", [])


def reference(field):
    match = re.search(r"Id of a `(\w+)`", field.get("description") or "")
    return match.group(1) if match else None


def choices(field):
    if field.get("enum"):
        return field["enum"]
    description = (field.get("description") or "").removeprefix("Stage: ")
    return [int(value) for value in re.findall(r"(?:^|, )(\d+) = ", description)]


def ulid(sequence, rng):
    instant = datetime.combine(TODAY, time(9), tzinfo=timezone.utc)
    number = (int(instant.timestamp() * 1000) << 80) | (sequence << 48) | rng.getrandbits(48)
    chars = []
    for _ in range(26):
        chars.append(BASE32[number & 31])
        number >>= 5
    return "".join(reversed(chars))


def make_ids(rng):
    ids = {}
    sequence = 0
    for key, count in COUNTS.items():
        generated = []
        for _ in range(count):
            sequence += 1
            generated.append(ulid(sequence, rng))
        ids[key] = generated
    ids["employees"][:len(MOCK_EMPLOYEE_IDS)] = list(MOCK_EMPLOYEE_IDS.values())
    return ids


def field_value(key, field, ids, rng, index):
    target = reference(field)
    if target:
        return ids[target][index % len(ids[target])]
    options = choices(field)
    if options:
        return rng.choice(options)
    kind = ftype(field)
    if key == "items":
        return [
            {"name": "جلسة تخطيط", "qty": 2, "price": 3500},
            {"name": "مراجعة التصميم", "qty": 1, "price": 4800},
        ]
    if key == "attachment":
        if index % 4:
            return None
        attachment_id = ulid(10_000 + index, rng)
        return {
            "id": attachment_id,
            "name": f"details-{index + 1}.pdf",
            "size": 48128,
            "mime": "application/pdf",
            "url": f"https://files.example.invalid/{attachment_id}.pdf",
            "image": False,
        }
    if key in {"amount", "price", "spend"}:
        return rng.randrange(25, 1200) * 100
    if key == "rate":
        return rng.randrange(70, 250)
    if key in {"probability", "progress", "allocation"}:
        return rng.randrange(10, 96, 5)
    if key == "hours":
        return rng.choice([2, 3.5, 5, 6, 7.5, 8])
    if kind in {"number", "integer"}:
        return rng.randint(1, 15)
    if kind == "string:date":
        shift = rng.randint(-18, 32) if key == "due" else -rng.randint(3, 90)
        return (TODAY + timedelta(days=shift)).isoformat()
    if kind == "string:email":
        return f"person{index + 1}@example.invalid"
    if kind == "string:uri":
        return f"https://erp.example.invalid/mock/{index + 1}"
    if key == "phone":
        return f"+20 10 0000 {index + 1:04}"
    if key == "time":
        return f"{9 + index % 8:02}:{(index % 2) * 30:02}"
    return {
        "category": "تطوير", "job": "مدير مشروع", "industry": "خدمات رقمية",
        "unit": "جلسة", "department": "التسليم", "schedule": "دفعتان",
        "original": "النطاق المتفق عليه", "impact": "تحديث جدول التنفيذ",
        "external": f"PM-{index + 100}", "objective": "توسيع قاعدة العملاء",
        "notes": "متابعة في الاجتماع القادم.",
    }.get(key, "متابعة")


PERSON_NAMES = [
    "مريم حسن", "عمر خالد", "سلمى شريف", "محمد سمير", "ندى إبراهيم",
    "أحمد أمين", "فاطمة حسين", "ياسمين علي", "يوسف عادل", "سارة محمود",
    "كريم طارق", "هنا سامي", "مصطفى جمال", "Nour Mostafa", "Lina Farid",
]
BUSINESSES = [
    "أفق للتقنية", "روافد للاستشارات", "نواة للتجارة", "الصفوة للخدمات",
    "مسار للتطوير", "الجسر للحلول", "توازن للمشروعات", "منارة للتسويق",
    "بيت التصميم", "بوصلة للأعمال", "شروق للتوزيع", "نقطة للنشر",
    "واحة للمحتوى", "دلتا للتعليم", "مجال للاستثمار", "Blue Nile Studio",
    "Cairo Fieldworks", "Atlas Learning",
]
WORK_TITLES = {
    "campaigns": ("إطلاق خدمات الربع الأول", "حملة التعريف بالمنصة", "نشرة العملاء"),
    "leads": ("استفسار عن تطوير متجر", "طلب استشارة تقنية", "اهتمام بخدمات التصميم"),
    "deals": ("تحديث بوابة العملاء", "تهيئة متجر رقمي", "ربط أنظمة المتابعة"),
    "proposals": ("عرض تطوير الواجهة", "عرض تشغيل المنصة", "عرض دعم ربع سنوي"),
    "services": ("تصميم واجهة", "تحليل متطلبات", "مراجعة تجربة المستخدم", "دعم تقني"),
    "activities": ("متابعة العرض", "اتصال لمراجعة النطاق", "تأكيد موعد الاجتماع"),
    "contracts": ("عقد تطوير المنصة", "عقد تشغيل ودعم", "عقد خدمات التصميم"),
    "requirements": ("متطلبات صلاحيات الفريق", "متطلبات التشغيل", "متطلبات تجربة التسجيل"),
    "onboarding": ("تجهيز حساب العميل", "جلسة تعريف بالفريق", "تسليم دليل البداية"),
    "health": ("مراجعة صحة الحساب", "متابعة استخدام المنصة", "تقييم نطاق الدعم"),
    "renewals": ("تجديد خطة الدعم", "تمديد اشتراك التشغيل", "إضافة خدمات تدريب"),
    "changes": ("تعديل صلاحيات الإدارة", "إضافة ملخص تقارير", "تحديث النطاق"),
    "projects": ("منصة خدمات العملاء", "تحسين نظام المتابعة", "إعادة تصميم المتجر", "Customer Portal"),
    "sprints": ("تهيئة البيئة", "تطوير تجربة التسجيل", "تحسينات الجودة"),
    "tasks": ("مراجعة وثائق التسليم", "ضبط نموذج البيانات", "اختبار مسار الطلب", "تحديث الواجهة"),
    "milestones": ("اعتماد التصميم", "تسليم النسخة التجريبية", "إطلاق الإصدار الأول"),
    "allocations": ("تخصيص للتصميم", "تخصيص للتطوير", "تخصيص للمراجعة"),
    "timesheets": ("ساعات تطوير", "ساعات مراجعة", "ساعات اجتماعات"),
    "risks": ("تأخر اعتماد النطاق", "تعارض جدول التسليم", "نقص بيانات الاختبار"),
    "acceptance": ("محضر قبول التسليم", "اعتماد الإصدار", "تأكيد قبول التصميم"),
    "calendar": ("اجتماع أسبوعي", "عرض تجربة العميل", "جلسة مراجعة المشروع"),
    "notifications": ("طلب اعتماد", "تحديث موعد تسليم", "رسالة متابعة"),
    "files": ("دليل المستخدم", "وثيقة النطاق", "ملخص الاجتماع", "Delivery Notes"),
}


def record_name(entity, index):
    if entity == "employees":
        return PERSON_NAMES[index]
    if entity == "clients":
        return BUSINESSES[index]
    if entity == "contacts":
        return f"{PERSON_NAMES[index % len(PERSON_NAMES)]} · {BUSINESSES[index % len(BUSINESSES)]}"
    options = WORK_TITLES[entity]
    label = options[index % len(options)]
    return f"{label} {1 + index // len(options)}"


def stage_for(entity, statuses, index, rng):
    if index < len(statuses):
        return statuses[index]
    weights = {
        "tasks": [16, 18, 22, 11, 10, 4, 7, 12],
        "projects": [17, 48, 14, 12, 9],
        "notifications": [45, 55],
        "leads": [22, 18, 13, 12, 12, 16, 7],
        "deals": [17, 15, 12, 13, 12, 23, 8],
        "renewals": [20, 20, 14, 12, 9, 18, 7],
    }.get(entity, [50, 25, 17, 8] if len(statuses) == 4 else None)
    return rng.choices(statuses, weights=weights, k=1)[0]



def align_records(records, rng):
    for campaign in records["campaigns"]:
        start = date.fromisoformat(campaign["date"])
        campaign["end"] = (start + timedelta(days=rng.randint(28, 84))).isoformat()

    for contract in records["contracts"]:
        start = TODAY - timedelta(days=rng.randint(110, 190))
        end = TODAY + timedelta(days=rng.randint(120, 260))
        contract.update(date=start.isoformat(), end=end.isoformat())

    contracts = {row["id"]: row for row in records["contracts"]}
    projects = {row["id"]: row for row in records["projects"]}
    progress_ranges = {0: (0, 12), 1: (22, 84), 2: (20, 65), 3: (30, 84), 4: (100, 100)}
    for project in projects.values():
        contract = contracts[project["contract"]]
        start = date.fromisoformat(contract["date"]) + timedelta(days=rng.randint(7, 28))
        end = date.fromisoformat(contract["end"]) - timedelta(days=rng.randint(15, 45))
        status = project["status"]
        if status == 0:
            start = TODAY + timedelta(days=rng.randint(3, 20))
        elif status == 2:
            end = TODAY + timedelta(days=rng.randint(8, 18))
        elif status in {3, 4}:
            end = TODAY - timedelta(days=rng.randint(5, 25))
        project.update(
            client=contract["client"],
            date=start.isoformat(),
            end=end.isoformat(),
            progress=rng.randint(*progress_ranges[status]),
        )

    sprints = {}
    for sprint in records["sprints"]:
        project = projects[sprint["project"]]
        start = max(date.fromisoformat(project["date"]), TODAY - timedelta(days=17))
        project_end = date.fromisoformat(project["end"])
        start = min(start, project_end - timedelta(days=14))
        sprint.update(date=start.isoformat(), end=(start + timedelta(days=14)).isoformat())
        sprints[sprint["project"]] = sprint

    earlier_tasks = {}
    tasks_by_project = {}
    for task in records["tasks"]:
        project = task["project"]
        sprint = sprints.get(project)
        task["sprint"] = sprint["id"] if sprint else None
        task["dependency"] = earlier_tasks.get(project)
        earlier_tasks[project] = task["id"]
        tasks_by_project.setdefault(project, []).append(task)

    active = [project for project in projects.values() if project["status"] == 1]
    for index, sheet in enumerate(records["timesheets"]):
        project = active[index % len(active)]
        work_date = TODAY - timedelta(days=1 + index % 56)
        choices_for_project = tasks_by_project[project["id"]]
        task = choices_for_project[index % len(choices_for_project)]
        sheet.update(project=project["id"], task=task["id"], date=work_date.isoformat())

    employee_count = len(records["employees"])
    for index, allocation in enumerate(records["allocations"]):
        person = index % employee_count
        is_second = index >= employee_count
        total_pair = (55, 60) if person < 3 else (35 + person % 15, 40 + person % 10)
        allocation["allocation"] = total_pair[int(is_second)]

    deals = {row["id"]: row for row in records["deals"]}
    for proposal in records["proposals"]:
        proposal["client"] = deals[proposal["deal"]]["client"]
    for renewal in records["renewals"]:
        renewal["client"] = contracts[renewal["contract"]]["client"]
    for change in records["changes"]:
        change["client"] = projects[change["project"]]["client"]
    milestones = {row["id"]: row for row in records["milestones"]}
    for acceptance in records["acceptance"]:
        project = projects[milestones[acceptance["milestone"]]["project"]]
        acceptance.update(project=project["id"], client=project["client"])

    for index, event in enumerate(records["calendar"]):
        event["date"] = (TODAY + timedelta(days=index - 12)).isoformat()



def generate(spec):
    rng = random.Random(SEED)
    ids = make_ids(rng)
    records = {}
    for entity, count in COUNTS.items():
        fields = properties(spec, entity)
        statuses = choices(fields["status"])
        rows = []
        for index in range(count):
            created = TODAY - timedelta(days=rng.randint(15, 150))
            updated = min(created + timedelta(days=rng.randint(1, 120)), TODAY)
            row = {
                "id": ids[entity][index],
                "code": f"{PREFIX[entity]}-{index + 1:04}",
                "name": record_name(entity, index),
                "status": stage_for(entity, statuses, index, rng),
                "lock_version": 1,
                "created_by": ids["employees"][index % len(ids["employees"])],
                "created_at": datetime.combine(created, time(9)).isoformat(),
                "updated_at": datetime.combine(updated, time(14)).isoformat(),
            }
            for key, field in fields.items():
                if key not in SYSTEM:
                    row[key] = field_value(key, field, ids, rng, index)
            rows.append(row)
        records[entity] = rows
    align_records(records, rng)
    return records


def write_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    records = generate(load())
    for key, rows in records.items():
        write_json(OUTPUT / f"{key}.json", {"data": rows})
    employees = {row["id"]: row for row in records["employees"]}
    personas = [
        {"role": role, "employee_id": employee_id, "name": employees[employee_id]["name"]}
        for role, employee_id in MOCK_EMPLOYEE_IDS.items()
    ]
    write_json(OUTPUT / "session.json", {"personas": personas})
    print(f"Generated {sum(map(len, records.values()))} records for {len(records)} entities.")


if __name__ == "__main__":
    main()
