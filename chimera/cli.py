"""Command line interface for CHIMERA."""

import argparse
import sys

from . import __version__, __author__, core, engine, runner
from .registry import LANGUAGES, BY_ID, root_dir, get


def _parse_langs(value):
    if not value:
        return None
    items = [x.strip() for x in value.split(",") if x.strip()]
    for item in items:
        if item not in BY_ID:
            raise ValueError("unknown language '%s'" % item)
    return items


def _header(text):
    print()
    print("  CHIMERA :: " + text)
    print("  " + "-" * (len(text) + 11))


def cmd_run(args):
    lang = get(args.lang)
    arg = args.arg if args.arg is not None else core.EXAMPLE_ARG.get(args.op, "")
    try:
        result = engine.run_one(args.lang, args.op, arg)
    except Exception as exc:
        print("  [!] %s" % exc, file=sys.stderr)
        return 1
    print("  %s(%s, %r)" % (args.lang, args.op, arg))
    print("  -> %s" % result)
    return 0


def cmd_all(args):
    arg = args.arg if args.arg is not None else core.EXAMPLE_ARG.get(args.op, "")
    try:
        langs = _parse_langs(args.langs)
    except ValueError as exc:
        print("  [!] %s" % exc, file=sys.stderr)
        return 1
    report = engine.run_all(args.op, arg, langs=langs, only_available=not args.unavailable)
    _header("fan-out: %s %r" % (args.op, arg))
    for lang_id, value in sorted(report["results"].items()):
        mark = "*" if value == report["consensus"] else " "
        print("  %s %-14s %s" % (mark, lang_id, value))
    for lang_id, err in sorted(report["errors"].items()):
        print("  x %-14s %s" % (lang_id, err[:90]))
    print()
    print("  consensus: %r  (%d/%d agreements)" % (
        report["consensus"], len(report["agreeing"]), len(report["results"])))
    return 0 if report["results"] else 1


def cmd_verify(args):
    try:
        langs = _parse_langs(args.langs)
    except ValueError as exc:
        print("  [!] %s" % exc, file=sys.stderr)
        return 1
    report = engine.verify(langs=langs, extended=not args.core)
    _header("conformance verification")
    total_p = total_f = 0
    for row in report:
        total_p += row["passed"]
        total_f += row["failed"]
        status = {"pass": "PASS", "fail": "FAIL", "skip": "skip"}[row["status"]]
        print("  %-4s %-14s %3d passed  %3d failed  %3d skipped" % (
            status, row["lang"], row["passed"], row["failed"], row["skipped"]))
        if isinstance(row["detail"], list):
            for problem in row["detail"]:
                print("         - %s" % problem)
    print()
    print("  TOTAL: %d passed, %d failed, %d languages available" % (
        total_p, total_f, sum(1 for r in report if r["status"] != "skip")))
    return 0 if total_f == 0 else 1


def cmd_langs(args):
    _header("%d languages" % len(LANGUAGES))
    for lang in LANGUAGES:
        state = "ready" if runner.available(lang) else "absent"
        if args.available and state == "absent":
            continue
        print("  %-14s %-16s %-10s %s" % (
            lang.id, lang.name, state, ", ".join(lang.ext) or "core only"))
    return 0


def cmd_ops(args):
    _header("operations")
    for op, desc in core.CORE_OPS.items():
        print("  %-12s core   %s" % (op, desc))
    for op, desc in core.EXTENDED_OPS.items():
        supporters = [l.id for l in LANGUAGES if op in l.ext]
        print("  %-12s ext    %s  [%d langs]" % (op, desc, len(supporters)))
    return 0


def cmd_doctor(args):
    _header("runtime doctor")
    rows = engine.doctor()
    ready = sum(1 for r in rows if r["path"])
    for r in rows:
        if r["path"]:
            print("  [+] %-14s %-14s %s" % (r["id"], r["probe"], r["path"]))
        else:
            print("  [-] %-14s %-14s not installed" % (r["id"], r["probe"]))
    print()
    print("  %d/%d runtimes available. langs root: %s" % (ready, len(rows), root_dir()))
    return 0


def cmd_repl(args):
    print("CHIMERA interactive mode. Type 'help', 'langs', 'ops', 'quit'.")
    while True:
        try:
            line = input("chimera> ").strip()
        except (EOFError, KeyboardInterrupt):
            print()
            return 0
        if not line:
            continue
        if line in ("quit", "exit", "q"):
            return 0
        if line == "help":
            print("  run <lang> <op> <arg>")
            print("  all <op> <arg>")
            print("  langs | ops | quit")
            continue
        parts = line.split(None, 2)
        try:
            if parts[0] == "run" and len(parts) >= 3:
                print("  -> " + engine.run_one(parts[1], parts[2], parts[3] if len(parts) > 3 else ""))
            elif parts[0] == "all" and len(parts) >= 2:
                rep = engine.run_all(parts[1], parts[2] if len(parts) > 2 else "")
                print("  consensus: %r (%d agree)" % (rep["consensus"], len(rep["agreeing"])))
            elif parts[0] == "langs":
                print("  " + ", ".join(l.id for l in LANGUAGES))
            elif parts[0] == "ops":
                print("  " + ", ".join(core.ALL_OPS))
            else:
                print("  unknown command")
        except Exception as exc:
            print("  [!] %s" % exc)


def cmd_info(args):
    print()
    print("  CHIMERA v%s - the polyglot developer utility engine" % __version__)
    print("  Author : %s" % __author__)
    print("  License: MIT")
    print("  Languages: %d   Operations: %d" % (len(LANGUAGES), len(core.ALL_OPS)))
    print("  Root   : %s" % root_dir())
    print("  Protocol: 'OP ARG' on stdin, result on stdout")
    return 0


def build_parser():
    p = argparse.ArgumentParser(
        prog="chimera",
        description="CHIMERA - one protocol, 37 language implementations.",
    )
    p.add_argument("-v", "--version", action="version", version="chimera " + __version__)
    sub = p.add_subparsers(dest="command")

    r = sub.add_parser("run", help="run one operation in one language")
    r.add_argument("lang", help="language id (see 'langs')")
    r.add_argument("op", help="operation (see 'ops')")
    r.add_argument("arg", nargs="?", help="argument (quote values with spaces)")
    r.set_defaults(func=cmd_run)

    a = sub.add_parser("all", help="fan an operation out to every available language")
    a.add_argument("op")
    a.add_argument("arg", nargs="?")
    a.add_argument("--langs", help="comma-separated language ids")
    a.add_argument("--unavailable", action="store_true", help="include missing runtimes")
    a.set_defaults(func=cmd_all)

    v = sub.add_parser("verify", help="run the conformance suite")
    v.add_argument("--langs", help="comma-separated language ids")
    v.add_argument("--core", action="store_true", help="skip extended ops")
    v.set_defaults(func=cmd_verify)

    l = sub.add_parser("langs", help="list languages")
    l.add_argument("--available", action="store_true")
    l.set_defaults(func=cmd_langs)

    o = sub.add_parser("ops", help="list operations")
    o.set_defaults(func=cmd_ops)

    d = sub.add_parser("doctor", help="check installed runtimes")
    d.set_defaults(func=cmd_doctor)

    rp = sub.add_parser("repl", help="interactive mode")
    rp.set_defaults(func=cmd_repl)

    i = sub.add_parser("info", help="about CHIMERA")
    i.set_defaults(func=cmd_info)

    return p


def main(argv=None):
    parser = build_parser()
    args = parser.parse_args(argv)
    if not hasattr(args, "func"):
        parser.print_help()
        return 0
    try:
        return args.func(args) or 0
    except Exception as exc:
        print("  [!] %s" % exc, file=sys.stderr)
        return 1
