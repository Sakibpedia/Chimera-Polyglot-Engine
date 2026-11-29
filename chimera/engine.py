"""High-level engine operations: run, fan-out, conformance verification, doctor."""

from collections import Counter

from . import core, runner
from .registry import LANGUAGES, BY_ID, get


def run_one(lang_id, op, arg="", timeout=45):
    lang = get(lang_id)
    return runner.run(lang, op, arg, timeout=timeout)


def run_all(op, arg="", langs=None, timeout=45, only_available=True):
    """Run an operation across many languages; return results and consensus."""
    selected = [get(x) for x in langs] if langs else list(LANGUAGES)
    results, errors = {}, {}
    for lang in selected:
        if only_available and not runner.available(lang):
            continue
        try:
            results[lang.id] = runner.run(lang, op, arg, timeout=timeout)
        except Exception as exc:
            errors[lang.id] = str(exc)
    counts = Counter(results.values())
    consensus, _ = counts.most_common(1)[0] if counts else (None, 0)
    agreeing = [k for k, v in results.items() if v == consensus] if consensus else []
    return {
        "op": op, "arg": arg, "results": results, "errors": errors,
        "consensus": consensus, "agreeing": agreeing, "counts": counts,
    }


def verify(langs=None, extended=True, timeout=45):
    """Run the conformance vectors against each chosen language."""
    selected = [get(x) for x in langs] if langs else list(LANGUAGES)
    vectors = core.VECTORS if extended else core.CORE_VECTORS
    report = []
    for lang in selected:
        if not runner.available(lang):
            report.append({"lang": lang.id, "status": "skip",
                           "detail": "%s not installed" % lang.probe,
                           "passed": 0, "failed": 0, "skipped": len(vectors)})
            continue
        passed = failed = 0
        problems = []
        for op, arg, expected in vectors:
            if op not in lang.ext and op in core.EXTENDED_OPS:
                continue
            try:
                got = runner.run(lang, op, arg, timeout=timeout)
                if got == expected:
                    passed += 1
                else:
                    failed += 1
                    problems.append("%s(%s): expected %r, got %r" % (op, arg, expected, got))
            except Exception as exc:
                failed += 1
                problems.append("%s(%s): %s" % (op, arg, exc))
        skipped = len(vectors) - passed - failed
        report.append({"lang": lang.id, "status": "pass" if failed == 0 else "fail",
                       "detail": problems[:5], "passed": passed,
                       "failed": failed, "skipped": skipped})
    return report


def doctor():
    """Report runtime availability."""
    return [{"id": lang.id, "name": lang.name, "probe": lang.probe,
             "path": runner.available(lang), "built": bool(lang.binary and lang.binary.exists())}
            for lang in LANGUAGES]


def ops_for(lang_id):
    lang = get(lang_id)
    return sorted(set(core.CORE_OPS) | set(lang.ext))
