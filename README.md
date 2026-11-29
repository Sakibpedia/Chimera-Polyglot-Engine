# CHIMERA

**One protocol. 37 languages. 14 operations. One executable.**

CHIMERA is a polyglot developer utility engine. The same set of utility operations
is implemented independently in **37 programming languages**, all speaking a tiny
line protocol (`OP ARG` in, result out). A Python command-line engine dispatches
work to any language, fans operations out across every installed runtime for
consensus checking, and runs a shared conformance suite. The whole thing ships as
a self-contained Windows `chimera.exe`.

> Named after the mythological creature assembled from many animals — a fitting
> name for a single program built from many languages.

---

## What's inside

| Item | Detail |
| --- | --- |
| Language implementations | **37** (`langs/<language>/`) |
| Operations | 14 (12 core + 2 extended) |
| Conformance vectors | 17 shared test cases |
| CLI | `python -m chimera` (Windows: `bin\chimera.exe`) |
| Executable | `bin/chimera.exe` (PyInstaller one-file, sources bundled) |
| Docs & media | `docs/`, `assets/` (logo, architecture diagram, screenshot, demo GIF + MP4) |
| Tests | `tests/test_chimera.py` + `python -m chimera verify` |
| CI | `ci.yml.example` (copy to `.github/workflows/ci.yml`) |

### The 37 languages

Python, JavaScript, TypeScript, Java, Go, Rust, C, C++, C#, PHP, Ruby, Perl,
Swift, Kotlin, Scala, Lua, R, Julia, Dart, Haskell, Elixir, Erlang, Clojure, F#,
Zig, Nim, Crystal, Groovy, Bash, PowerShell, Fortran, OCaml, Scheme (Racket),
Pascal (FreePascal), Objective-C, CoffeeScript, VB.NET.

### Operations

| Core (all 37 languages) | Extended (subset) |
| --- | --- |
| `echo`, `upper`, `lower`, `reverse`, `palindrome`, `rot13`, `words`, `fib`, `prime`, `fact`, `sum`, `sort` | `b64`, `sha256` |

---

## Quick start

```powershell
# 1. See what is installed
python -m chimera doctor

# 2. Run one operation in one language
python -m chimera run python rot13 "Hello World"
#   -> Uryyb Jbeyq

# 3. Run the same operation everywhere and check consensus
python -m chimera all fib 10

# 4. Run the conformance suite over all installed runtimes
python -m chimera verify

# 5. Or use the packaged executable
bin\chimera.exe info
bin\chimera.exe run python sha256 hello
```

`chimera --help` lists every command. `chimera repl` opens an interactive shell.

See [docs/USAGE.md](docs/USAGE.md) for the full command reference and
[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the protocol and design.

---

## The protocol

Every language module reads exactly one line from standard input and writes
exactly one line to standard output:

```
stdin:   rot13 Hello World\n
stdout:  Uryyb Jbeyq\n
```

- Argument separator: the first space. Numeric ops take comma-separated integers.
- Booleans are lowercase `true` / `false`.
- No JSON, no third-party packages, no configuration files in the leaf modules.
  This keeps each implementation small enough to audit and easy to port.

The orchestrator (`chimera/`) handles argument parsing, language discovery,
availability checks, compilation of native modules, fan-out, consensus voting,
and verification.

---

## Building the executable

```powershell
python -m pip install pyinstaller
python build_exe.py
# -> bin/chimera.exe
```

The one-file executable bundles all `langs/` sources and uses `CHIMERA_HOME`
(or its own extraction directory) to find them. It can run any operation for
which a language runtime is installed on the host.

---

## Media

- `assets/chimera-logo.png` — project logo
- `assets/architecture.png` — architecture diagram
- `assets/cli-screenshot.png` — CLI in action
- `assets/demo.gif` and `assets/demo.mp4` — animated usage walkthrough

---

## Contributing

Adding a language is a small, well-defined task. See
[CONTRIBUTING.md](CONTRIBUTING.md) for the recipe and checklist.

## License

MIT — see [LICENSE](LICENSE).

Built by **S M Nazmuz Sakib**.
