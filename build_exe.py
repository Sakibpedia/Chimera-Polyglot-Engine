"""Build the standalone Windows executable for CHIMERA.

    python build_exe.py

Output: dist/chimera.exe  (one file, language sources bundled inside).
Requires: pip install pyinstaller
"""

import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def main():
    pyinstaller = shutil.which("pyinstaller")
    if not pyinstaller:
        print("Installing PyInstaller...")
        subprocess.check_call([sys.executable, "-m", "pip", "install", "pyinstaller"])

    cmd = [
        sys.executable, "-m", "PyInstaller", "--noconfirm", "--clean",
        "--onefile", "--name", "chimera",
        "--add-data", "langs%slangs" % os.pathsep,
        "--add-data", "README.md" + os.pathsep + ".",
        "--hidden-import", "chimera.registry",
        "--hidden-import", "chimera.engine",
        "--hidden-import", "chimera.runner",
        str(ROOT / "chimera_entry.py"),
    ]
    print("Running:", " ".join(cmd))
    subprocess.check_call(cmd, cwd=str(ROOT))
    exe = ROOT / "dist" / "chimera.exe"
    if exe.exists():
        dest = ROOT / "bin" / "chimera.exe"
        dest.parent.mkdir(exist_ok=True)
        shutil.copy2(exe, dest)
        print("OK ->", dest, "(%d bytes)" % dest.stat().st_size)
    else:
        print("Build finished but no exe found at", exe)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
