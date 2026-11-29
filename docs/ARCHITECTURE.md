# Architecture

## Layers

```
                       +---------------------+
   user  ------------> |  CLI (chimera/cli)  |
                       +----------+----------+
                                  |
                       +----------v----------+
                       | Engine (fan-out,    |
                       | verify, doctor)     |
                       +----------+----------+
                                  |
                       +----------v----------+
                       | Runner (subprocess, |
                       | build, protocol)    |
                       +----------+----------+
                                  |
       +--------------------------+--------------------------+
       |        |        |        |        |        |        |
   Python     Go      Bash   PowerShell   Java    Rust    ... 37
  main.py   main.go  main.sh  main.ps1  Main.java  main.rs
```

## Why a line protocol?

A JSON-over-stdin protocol would have required JSON libraries in every one of
37 languages, including Fortran, Pascal, OCaml and Bash. The line protocol
`OP ARG` -> `RESULT` is expressible in essentially any language with only
string and integer primitives. It also makes the leaf modules readable: each
one is a single self-contained file with a `switch`/`case` and no dependencies.

The Python engine is the "rich" layer: argument parsing, capability registry,
colours/pretty output, compilation management, timeouts, and consensus voting.

## Registry

`chimera/registry.py` is the single source of truth. Each language entry records:

- `id`, `name`, `source file`
- `probe` — executable used for availability detection
- `run` command template (`{src}`, `{dir}`, `{bin}` placeholders)
- optional `build` command and `artifact` path (C, C++, Fortran, Pascal, Obj-C)
- `ext` — extended operations this implementation provides

Adding a language means adding one entry plus one source file.

## Availability detection

`chimera/runner.py` does more than `shutil.which`:

- Prefers Git Bash on Windows over the WSL stub.
- Treats a JRE-only Java installation as unavailable (single-file source
  launching needs `javac`).
- Requires an SDK for `dotnet` languages and a linker for Rust on Windows.

This keeps `verify` results honest.

## Consensus

`chimera all` runs an operation across all available languages, groups identical
results, and reports the most common one. This is a practical cross-check that
the independent implementations agree — the same idea as a test oracle, but
with 37 independent oracles.

## Conformance suite

`chimera/core.py` holds 17 `(op, argument, expected)` vectors covering every
core and extended operation. `chimera verify` executes each vector in every
available language, skipping operations a language does not advertise.

## Packaging

`build_exe.py` invokes PyInstaller with `--onefile` and
`--add-data "langs;langs"`. At runtime `chimera.registry.root_dir()` resolves
the source directory from, in order: `CHIMERA_HOME`, `sys._MEIPASS` (PyInstaller
extraction dir), the directory of the executable, the package parent, and the
current working directory.
