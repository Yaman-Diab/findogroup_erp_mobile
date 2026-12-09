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


def record_name(entity, index):
    return f"{PREFIX[entity]} {index + 1:02}"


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
                "status": statuses[index % len(statuses)],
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
    return records


def write_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    records = generate(load())
    for key, rows in records.items():
        write_json(OUTPUT / f"{key}.json", {"data": rows})
    print(f"Generated {sum(map(len, records.values()))} records for {len(records)} entities.")


if __name__ == "__main__":
    main()
