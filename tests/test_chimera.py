"""Tests for the CHIMERA orchestrator and the language conformance vectors."""

import pytest

from chimera import core, engine, runner
from chimera.registry import LANGUAGES, get


def test_registry_size_and_uniqueness():
    assert len(LANGUAGES) >= 30
    assert len({lang.id for lang in LANGUAGES}) == len(LANGUAGES)
    assert len({lang.file for lang in LANGUAGES}) == len(LANGUAGES)


def test_every_language_implements_core_ops():
    for lang in LANGUAGES:
        assert all(lang.supports(op) for op in core.CORE_OPS), lang.id


def test_all_sources_exist():
    from chimera.registry import root_dir
    for lang in LANGUAGES:
        assert (root_dir() / "langs" / lang.id / lang.file).exists(), lang.id


def test_reference_implementation():
    report = engine.verify(langs=["python"])
    row = report[0]
    assert row["status"] == "pass"
    assert row["failed"] == 0


@pytest.mark.parametrize("lang_id", [l.id for l in LANGUAGES if runner.available(l)])
def test_available_language_conformance(lang_id):
    report = engine.verify(langs=[lang_id])
    row = report[0]
    assert row["status"] == "pass", row["detail"]


def test_consensus():
    available = [l.id for l in LANGUAGES if runner.available(l)]
    if len(available) < 2:
        pytest.skip("fewer than two runtimes installed")
    report = engine.run_all("rot13", "Hello World", langs=available)
    assert report["consensus"] == "Uryyb Jbeyq"
    assert len(report["agreeing"]) == len(available)


def test_unknown_language():
    with pytest.raises(ValueError):
        get("not-a-language")
