#!/usr/bin/env python3
"""Progress tracker for docs/ai/PROGRESS.md (token-cheap: never edit the table by hand).

  python tools/progress.py next                 -> prints the next runnable task (resumes a 'doing' task first)
  python tools/progress.py status               -> counts + next task
  python tools/progress.py start T05            -> mark doing
  python tools/progress.py done T05 [--unverified]  -> mark done (✅) or done-unverified (✅*)
  python tools/progress.py block T05 "reason"   -> mark blocked
  python tools/progress.py note T05 "text"      -> set the Note cell (e.g. 'resume at step S3')
  python tools/progress.py handoff < text       -> REPLACE the 'Current handoff' section with stdin
  python tools/progress.py assume "text"        -> add one line to Assumptions & decisions
  python tools/progress.py report T05 < text    -> APPEND the report of T05 to the Reports section (stdin)
"""
import re, sys, datetime, pathlib

P = pathlib.Path(__file__).resolve().parent.parent / "docs/ai/PROGRESS.md"
TS, TE = "<!-- TABLE:START -->", "<!-- TABLE:END -->"
HS, HE = "<!-- HANDOFF:START -->", "<!-- HANDOFF:END -->"
AE = "<!-- ASSUMPTIONS:END -->"
EMO = {"todo": "⬜", "doing": "🔄", "done": "✅", "done-unverified": "✅*", "blocked": "⛔"}
REV = {v: k for k, v in EMO.items()}
DONE = ("done", "done-unverified")


def read():
    return P.read_text(encoding="utf-8")


def parse(txt):
    a, b = txt.index(TS) + len(TS), txt.index(TE)
    rows = []
    for line in txt[a:b].strip().splitlines():
        if not line.startswith("| T"):
            continue
        c = [x.strip() for x in line.strip().strip("|").split("|")]
        deps = [x for x in re.split(r"[,\s]+", c[2]) if x and x != "-"]
        rows.append(dict(id=c[0], title=c[1], deps=deps, status=REV.get(c[3], "todo"),
                         file=c[4], note=c[5] if len(c) > 5 else ""))
    return rows


def write(txt, rows):
    head = "\n| ID | Task | Depends | Status | Prompt | Note |\n|---|---|---|---|---|---|\n"
    body = "\n".join(f"| {r['id']} | {r['title']} | {', '.join(r['deps']) or '-'} | {EMO[r['status']]} | {r['file']} | {r['note']} |" for r in rows)
    a, b = txt.index(TS) + len(TS), txt.index(TE)
    P.write_text(txt[:a] + head + body + "\n" + txt[b:], encoding="utf-8")


def nxt(rows):
    ok = {r["id"] for r in rows if r["status"] in DONE}
    for r in rows:
        if r["status"] == "doing":
            return r, True
    for r in rows:
        if r["status"] == "todo" and all(d in ok for d in r["deps"]):
            return r, False
    return None, False


def main():
    if len(sys.argv) < 2:
        print(__doc__); return
    cmd, args = sys.argv[1], [a for a in sys.argv[2:] if not a.startswith("--")]
    txt = read(); rows = parse(txt)
    byid = {r["id"]: r for r in rows}
    if cmd == "next":
        r, resume = nxt(rows)
        if r:
            print(f"{r['id']} {r['file']} {'[RESUME: ' + r['note'] + ']' if resume else ''}".strip())
        elif all(x["status"] in DONE for x in rows):
            print("ALL DONE")
        else:
            print("BLOCKED: " + ", ".join(f"{x['id']}({x['note']})" for x in rows if x["status"] == "blocked"))
    elif cmd == "status":
        n = {k: sum(1 for r in rows if r["status"] == k) for k in EMO}
        print(" ".join(f"{EMO[k]}{v}" for k, v in n.items()), f"/ {len(rows)} tasks")
        r, resume = nxt(rows)
        print("next:", f"{r['id']} {r['title']}" if r else "none")
    elif cmd in ("start", "done", "block", "note") and args:
        r = byid.get(args[0])
        if not r:
            sys.exit(f"unknown task {args[0]}")
        if cmd == "start":
            r["status"] = "doing"
        elif cmd == "done":
            r["status"] = "done-unverified" if "--unverified" in sys.argv else "done"; r["note"] = ""
        elif cmd == "block":
            r["status"] = "blocked"; r["note"] = args[1] if len(args) > 1 else "blocked"
        else:
            r["note"] = args[1] if len(args) > 1 else ""
        write(txt, rows)
        print(f"{r['id']} -> {r['status']}")
    elif cmd == "handoff":
        body = sys.stdin.read().strip()
        a, b = txt.index(HS) + len(HS), txt.index(HE)
        P.write_text(txt[:a] + "\n" + body + "\n" + txt[b:], encoding="utf-8")
        print("handoff updated")
    elif cmd == "assume" and args:
        i = txt.index(AE)
        P.write_text(txt[:i] + f"- {args[0]}\n" + txt[i:], encoding="utf-8")
        print("assumption logged")
    elif cmd == "report" and args:
        r = byid.get(args[0])
        body = sys.stdin.read().strip()
        stamp = datetime.date.today().isoformat()
        mark = EMO.get(r["status"], "") if r else ""
        with P.open("a", encoding="utf-8") as f:
            f.write(f"\n### {args[0]} — {r['title'] if r else ''} {mark} ({stamp})\n{body}\n")
        print("report appended")
    else:
        print(__doc__)


if __name__ == "__main__":
    main()
