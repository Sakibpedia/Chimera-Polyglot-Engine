"""Subprocess execution of a language module using the CHIMERA line protocol."""

import os
import shutil
import subprocess
import sys
from functools import lru_cache
from pathlib import Path

from .registry import BY_ID, Language, get, root_dir


class ChimeraError(Exception):
    """Something went wrong while running a language implementation."""


def available(lang: Language):
    """Return the tool path if this language can actually run here, else None."""
    return _available(lang.id, lang.probe)


@lru_cache(maxsize=None)
def _available(lang_id, probe):
    # Git Bash is preferred over the WSL stub that Windows puts on PATH.
    if lang_id == "bash":
        git_bash = r"C:\Program Files\Git\bin\bash.exe"
        if os.path.exists(git_bash):
            return git_bash

    found = shutil.which(probe)
    if not found:
        return None

    # A JRE cannot compile single-file Java source.
    if lang_id == "java" and not shutil.which("javac"):
        return None
    # dotnet without an SDK cannot `dotnet run` a project.
    if probe == "dotnet":
        try:
            out = subprocess.run(["dotnet", "--list-sdks"], capture_output=True,
                                 text=True, timeout=10).stdout.strip()
            if not out:
                return None
        except Exception:
            return None
    # rustc without a linker cannot produce an executable on Windows.
    if lang_id == "rust" and sys.platform == "win32" and not shutil.which("link.exe"):
        return None
    return found


def _expand(tokens: tuple, lang: Language):
    src = lang.source
    out = []
    for t in tokens:
        out.append(
            t.replace("{src}", str(src))
             .replace("{dir}", str(lang.directory))
             .replace("{bin}", str(lang.binary) if lang.binary else "")
             .replace("{proj}", str(lang.directory))
        )
    return out


def build(lang: Language, timeout=180):
    """Compile a language module if it needs a build step."""
    if not lang.build:
        return
    probe = available(lang)
    if not probe:
        raise ChimeraError("%s not found - cannot build %s" % (lang.probe, lang.name))
    cmd = _expand(lang.build, lang)
    proc = subprocess.run(cmd, cwd=str(lang.directory), capture_output=True,
                          text=True, timeout=timeout, encoding="utf-8", errors="replace")
    if proc.returncode != 0:
        raise ChimeraError("build failed for %s: %s" % (
            lang.name, (proc.stderr or proc.stdout).strip()[:500]))


def run(lang: Language, op: str, arg: str = "", timeout=45, auto_build=True):
    """Run one operation in one language and return its result line."""
    if not lang.supports(op):
        raise ChimeraError("%s does not implement '%s'" % (lang.name, op))
    if not lang.source.exists():
        raise ChimeraError("source not found: %s" % lang.source)
    probe = available(lang)
    if not probe and not lang.artifact:
        raise ChimeraError("%s runtime not installed (need '%s')" % (lang.name, lang.probe))
    if lang.build and auto_build and (not lang.binary or not lang.binary.exists()):
        build(lang, timeout=timeout)

    cmd = _expand(lang.run, lang)
    if probe and cmd[0] in (lang.probe, os.path.basename(lang.probe)):
        cmd[0] = probe
    payload = op + (" " + arg if arg else "") + "\n"
    try:
        proc = subprocess.run(cmd, input=payload.encode("utf-8"),
                              cwd=str(lang.directory), capture_output=True,
                              timeout=timeout)
    except FileNotFoundError:
        raise ChimeraError("command not found: %s" % cmd[0])
    except subprocess.TimeoutExpired:
        raise ChimeraError("timed out after %ss" % timeout)

    stdout = proc.stdout.decode("utf-8", errors="replace")
    stderr = proc.stderr.decode("utf-8", errors="replace")
    if proc.returncode != 0:
        message = (stderr or stdout or "non-zero exit").strip()
        raise ChimeraError("exit %d: %s" % (proc.returncode, message[:400]))

    lines = [line.rstrip("\r") for line in stdout.replace("\r\n", "\n").split("\n") if line != ""]
    if not lines:
        raise ChimeraError("no output")
    result = lines[-1].strip()
    if result == "ERROR: unknown op":
        raise ChimeraError("language module rejected operation '%s'" % op)
    return result
