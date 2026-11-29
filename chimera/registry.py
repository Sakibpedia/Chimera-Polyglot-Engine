"""The registry of 37 language implementations.

Each entry describes one language module: where its source lives, how to
launch it, how to build it (for compiled languages), which executable to
probe for, and which extended operations it implements.

All entries implement the 12 core operations.  `ext` lists optional ones.
"""

from dataclasses import dataclass, field
from pathlib import Path
import os
import sys


@dataclass(frozen=True)
class Language:
    id: str
    name: str
    file: str
    probe: str
    run: tuple
    build: tuple = ()
    artifact: str = ""
    ext: tuple = ()
    note: str = ""

    @property
    def source(self):
        return root_dir() / "langs" / self.id / self.file

    @property
    def directory(self):
        return root_dir() / "langs" / self.id

    @property
    def binary(self):
        return self.directory / self.artifact if self.artifact else None

    def supports(self, op):
        from .core import CORE_OPS
        return op in CORE_OPS or op in self.ext


def root_dir():
    """Locate the directory that contains langs/ (works from source and .exe)."""
    candidates = []
    env = os.environ.get("CHIMERA_HOME")
    if env:
        candidates.append(Path(env))
    if getattr(sys, "frozen", False):
        candidates.append(Path(getattr(sys, "_MEIPASS", ".")))
        candidates.append(Path(sys.executable).resolve().parent)
    candidates.append(Path(__file__).resolve().parent.parent)
    candidates.append(Path.cwd())
    for c in candidates:
        if (c / "langs").is_dir():
            return c
    # fall back to the package parent even if langs is missing
    return Path(__file__).resolve().parent.parent


CORE = ("echo upper lower reverse palindrome rot13 words fib prime fact sum sort".split())

# (id, display name, source file, probe, run cmd, build cmd, artifact, ext, note)
_SPECS = [
    ("python",       "Python",        "main.py",     "python",   ("python", "{src}"), (), "", ("b64", "sha256"), "Reference implementation"),
    ("javascript",   "JavaScript",    "main.js",     "node",     ("node", "{src}"), (), "", ("b64", "sha256"), "Node.js"),
    ("typescript",   "TypeScript",    "main.ts",     "node",     ("node", "{dir}/main.js"), ("tsc", "{src}", "--outDir", "{dir}", "--target", "es2020"), "main.js", ("b64", "sha256"), "Pre-compiled main.js is bundled"),
    ("java",         "Java",          "Main.java",   "java",     ("java", "{src}"), (), "", ("b64", "sha256"), "Single-file source launcher"),
    ("go",           "Go",            "main.go",     "go",       ("go", "run", "{src}"), (), "", ("b64", "sha256"), ""),
    ("rust",         "Rust",          "main.rs",     "cargo",    ("cargo", "run", "--quiet", "--manifest-path", "{dir}/Cargo.toml"), (), "", (), "Cargo project"),
    ("c",            "C",             "main.c",      "gcc",      ("{bin}",), ("gcc", "-O2", "-o", "{bin}", "{src}"), "chimera-c", (), "C99"),
    ("cpp",          "C++",           "main.cpp",    "g++",      ("{bin}",), ("g++", "-O2", "-o", "{bin}", "{src}"), "chimera-cpp", (), "C++17"),
    ("csharp",       "C#",            "Main.cs",     "dotnet",   ("dotnet", "run", "--project", "{dir}/chimera.csproj"), (), "", ("b64", "sha256"), ".NET 8"),
    ("php",          "PHP",           "main.php",    "php",      ("php", "{src}"), (), "", ("b64", "sha256"), ""),
    ("ruby",         "Ruby",          "main.rb",     "ruby",     ("ruby", "{src}"), (), "", ("b64", "sha256"), ""),
    ("perl",         "Perl",          "main.pl",     "perl",     ("perl", "{src}"), (), "", ("b64", "sha256"), ""),
    ("swift",        "Swift",         "main.swift",  "swift",    ("swift", "{src}"), (), "", ("b64",), "Foundation"),
    ("kotlin",       "Kotlin",        "main.kts",    "kotlinc",  ("kotlinc", "-script", "{src}"), (), "", ("b64", "sha256"), ""),
    ("scala",        "Scala",         "main.scala",  "scala",    ("scala", "{src}"), (), "", ("b64", "sha256"), "Scala 3 script"),
    ("lua",          "Lua",           "main.lua",    "lua",      ("lua", "{src}"), (), "", (), "Lua 5.3+"),
    ("r",            "R",             "main.R",      "Rscript",  ("Rscript", "{src}"), (), "", (), ""),
    ("julia",        "Julia",         "main.jl",     "julia",    ("julia", "{src}"), (), "", ("b64",), ""),
    ("dart",         "Dart",          "main.dart",   "dart",     ("dart", "{src}"), (), "", ("b64",), ""),
    ("haskell",      "Haskell",       "Main.hs",     "runghc",   ("runghc", "{src}"), (), "", (), "Haskell 2010"),
    ("elixir",       "Elixir",        "main.exs",    "elixir",   ("elixir", "{src}"), (), "", ("b64", "sha256"), "BEAM / OTP"),
    ("erlang",       "Erlang",        "main.escript","escript",  ("escript", "{src}"), (), "", ("b64",), ""),
    ("clojure",      "Clojure",       "main.clj",    "clojure",  ("clojure", "-M", "{src}"), (), "", ("b64", "sha256"), "JVM"),
    ("fsharp",       "F#",            "Main.fs",     "dotnet",   ("dotnet", "fsi", "{src}"), (), "", ("b64", "sha256"), ""),
    ("zig",          "Zig",           "main.zig",    "zig",      ("zig", "run", "{src}"), (), "", (), "Zig 0.12+"),
    ("nim",          "Nim",           "main.nim",    "nim",      ("nim", "c", "-r", "--hints:off", "{src}"), (), "", (), ""),
    ("crystal",      "Crystal",       "main.cr",     "crystal",  ("crystal", "run", "{src}"), (), "", ("b64", "sha256"), ""),
    ("groovy",       "Groovy",        "main.groovy", "groovy",   ("groovy", "{src}"), (), "", ("b64", "sha256"), "JVM"),
    ("bash",         "Bash",          "main.sh",     "bash",     ("bash", "{src}"), (), "", ("b64", "sha256"), ""),
    ("powershell",   "PowerShell",    "main.ps1",    "powershell",("powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "{src}"), (), "", ("b64", "sha256"), ""),
    ("fortran",      "Fortran",       "main.f90",    "gfortran", ("{bin}",), ("gfortran", "-O2", "-o", "{bin}", "{src}"), "chimera-f90", (), "Fortran 2008"),
    ("ocaml",        "OCaml",         "main.ml",     "ocaml",    ("ocaml", "{src}"), (), "", (), ""),
    ("scheme",       "Scheme/Racket", "main.rkt",    "racket",   ("racket", "{src}"), (), "", (), "Racket"),
    ("pascal",       "Pascal",        "Main.pas",    "fpc",      ("{bin}",), ("fpc", "-O2", "-o{bin}", "{src}"), "chimera-pas", (), "FreePascal"),
    ("objectivec",   "Objective-C",   "Main.m",      "clang",    ("{bin}",), ("clang", "-O2", "-framework", "Foundation", "-o", "{bin}", "{src}"), "chimera-objc", ("b64",), "macOS / GNUstep"),
    ("coffeescript", "CoffeeScript",  "main.coffee", "coffee",   ("coffee", "{src}"), (), "", ("b64", "sha256"), ""),
    ("vbnet",        "VB.NET",        "Main.vb",     "dotnet",   ("dotnet", "run", "--project", "{dir}/chimera.vbproj"), (), "", ("b64", "sha256"), ".NET 8"),
]

LANGUAGES = tuple(
    Language(s[0], s[1], s[2], s[3], s[4], s[5], s[6], s[7], s[8]) for s in _SPECS
)
BY_ID = {lang.id: lang for lang in LANGUAGES}


def get(lang_id):
    try:
        return BY_ID[lang_id]
    except KeyError:
        raise ValueError("Unknown language: %s" % lang_id)
