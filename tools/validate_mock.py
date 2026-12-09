#!/usr/bin/env python3
"""Validate the offline ERP data against the API facts and fixture rules."""

import json
import re
from collections import Counter
from datetime import date, datetime, timedelta

from api_entity import ftype, load
from gen_mock import COUNTS, MOCK_EMPLOYEE_IDS, OUTPUT, SYSTEM, TODAY, choices, properties, reference, required_fields


ULID = re.compile(r"[0-7][0-9A-HJKMNP-TV-Z]{25}")


def read_payload(filename, issues):
    try:
        payload = json.loads((OUTPUT / filename).read_text(encoding="utf-8"))
        if not isinstance(payload, dict):
            raise ValueError("expected an object")
        return payload
    except (OSError, ValueError) as error:
        issues.append(f"{filename}: {error}")
        return {}


def read_records(issues):
    tables = {}
    all_ids = set()
    for key, expected_count in COUNTS.items():
        data = read_payload(f"{key}.json", issues).get("data")
        if not isinstance(data, list):
            issues.append(f"{key}: missing record array")
            tables[key] = {}
            continue
        if len(data) != expected_count:
            issues.append(f"{key}: expected {expected_count} rows, got {len(data)}")
        table = {}
        for row in data:
            record_id = row.get("id") if isinstance(row, dict) else None
            if not isinstance(record_id, str) or not ULID.fullmatch(record_id):
                issues.append(f"{key}: invalid record id {record_id!r}")
                continue
            if record_id in all_ids:
                issues.append(f"{key}/{record_id}: duplicate id")
            all_ids.add(record_id)
            table[record_id] = row
        tables[key] = table
    return tables


def parse_day(value):
    try:
        day = date.fromisoformat(value)
    except (TypeError, ValueError):
        return None
    return day if day.isoformat() == value else None


def validate_schema(spec, tables, issues):
    for key, table in tables.items():
        fields = properties(spec, key)
        required = required_fields(spec, key)
        for record_id, row in table.items():
            where = f"{key}/{record_id}"
            for field_name in (set(row) - set(fields)) | (SYSTEM - set(row)):
                issues.append(f"{where}: unexpected or missing field {field_name}")
            for field_name in required:
                value = row.get(field_name)
                if value is None or isinstance(value, str) and not value.strip() or value == []:
                    issues.append(f"{where}: missing required {field_name}")
            for name, field in fields.items():
                value = row.get(name)
                if value is None:
                    continue
                target = reference(field)
                if name == "created_by":
                    target = "employees"
                if target and (not isinstance(value, str) or value not in tables.get(target, {})):
                    issues.append(f"{where}: invalid {name} reference to {target}")
                allowed = choices(field)
                if allowed and (isinstance(value, bool) or value not in allowed):
                    issues.append(f"{where}: invalid {name} choice {value!r}")
                if name == "attachment" and (
                    not isinstance(value, dict)
                    or not isinstance(value.get("id"), str)
                    or not ULID.fullmatch(value["id"])
                ):
                    issues.append(f"{where}: invalid attachment id")
                if ftype(field) == "string:date" and parse_day(value) is None:
                    issues.append(f"{where}: invalid {name} date {value!r}")
            for name in ("status", "lock_version"):
                if type(row.get(name)) is not int:
                    issues.append(f"{where}: {name} must be an integer")
            if row.get("lock_version") != 1:
                issues.append(f"{where}: initial lock_version must be 1")
            start, end = parse_day(row.get("date")), parse_day(row.get("end"))
            if start and end and end <= start:
                issues.append(f"{where}: end must follow start")
            try:
                created = datetime.fromisoformat(row["created_at"])
                updated = datetime.fromisoformat(row["updated_at"])
                if updated < created:
                    issues.append(f"{where}: updated_at precedes created_at")
            except (KeyError, TypeError, ValueError):
                issues.append(f"{where}: invalid created_at or updated_at")


def validate_relationships(tables, issues):
    for record_id, project in tables["projects"].items():
        contract = tables["contracts"].get(project.get("contract"))
        if not contract:
            continue
        start = parse_day(project.get("date"))
        end = parse_day(project.get("end"))
        parent_start = parse_day(contract.get("date"))
        parent_end = parse_day(contract.get("end"))
        if not all((start, end, parent_start, parent_end)) or not parent_start <= start < end <= parent_end:
            issues.append(f"projects/{record_id}: dates must be inside the contract")
        if project.get("client") != contract.get("client"):
            issues.append(f"projects/{record_id}: client differs from the contract")
        progress = project.get("progress")
        if type(progress) not in (int, float) or not 0 <= progress <= 100:
            issues.append(f"projects/{record_id}: progress must be between 0 and 100")
        elif project.get("status") == 4 and progress != 100:
            issues.append(f"projects/{record_id}: completed project must be at 100%")

    for record_id, sheet in tables["timesheets"].items():
        project = tables["projects"].get(sheet.get("project"), {})
        task = tables["tasks"].get(sheet.get("task"), {})
        work_day = parse_day(sheet.get("date"))
        if not work_day or not TODAY - timedelta(weeks=8) <= work_day < TODAY:
            issues.append(f"timesheets/{record_id}: date must be in the previous eight weeks")
        if project.get("status") != 1 or task.get("project") != sheet.get("project"):
            issues.append(f"timesheets/{record_id}: expected a task on the active project")

    totals = Counter()
    for allocation in tables["allocations"].values():
        percentage = allocation.get("allocation")
        employee = allocation.get("employee")
        if type(percentage) in (int, float) and isinstance(employee, str):
            totals[employee] += percentage
    overloaded = sum(percent > 100 for percent in totals.values())
    if overloaded not in (2, 3):
        issues.append(f"allocations: expected two or three overloaded people, got {overloaded}")

    personas = read_payload("session.json", issues).get("personas")
    if not isinstance(personas, list):
        issues.append("session.json: expected a personas array")
        return
    found = {
        persona.get("role"): persona.get("employee_id")
        for persona in personas
        if isinstance(persona, dict) and isinstance(persona.get("role"), str)
    }
    if found != MOCK_EMPLOYEE_IDS or not all(employee in tables["employees"] for employee in found.values()):
        issues.append("session.json: expected the three canonical employee personas")
    for employee in MOCK_EMPLOYEE_IDS.values():
        if not any(row.get("owner") == employee for row in tables["tasks"].values()):
            issues.append(f"tasks: persona {employee} owns no tasks")


def main():
    issues = []
    tables = read_records(issues)
    validate_schema(load(), tables, issues)
    if not issues:
        validate_relationships(tables, issues)
    if issues:
        for issue in issues[:12]:
            print(issue)
        print(f"MOCK FAIL: {len(issues)} issue(s)")
        return 1
    print("MOCK OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
