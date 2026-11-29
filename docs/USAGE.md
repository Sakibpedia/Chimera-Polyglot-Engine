# CHIMERA — Usage Guide

## Installation

No installation is required to run from source; Python 3.9+ is enough for the
engine itself. Language modules need their own runtimes only for the operations
you want to execute.

```powershell
git clone https://github.com/Sakibpedia/Chimera-Polyglot-Engine.git
cd Chimera-Polyglot-Engine
python -m chimera doctor
```

To use the packaged executable, download `bin/chimera.exe` (or build it with
`python build_exe.py`). No Python installation is needed on the target machine.

---

## Commands

### `chimera run <lang> <op> [arg]`

Runs one operation in one language.

```powershell
python -m chimera run python upper "hello world"     # HELLO WORLD
python -m chimera run go fib 20                      # 6765
python -m chimera run bash sort "9,2,7,1"            # 1,2,7,9
python -m chimera run python sha256 chimera          # hex digest
```

If `arg` is omitted, a sensible example argument is used for that operation.

### `chimera all <op> [arg] [--langs a,b,c] [--unavailable]`

Fans out to every available (or selected) language and reports the majority
result. A `*` marks agreement with the consensus.

```powershell
python -m chimera all rot13 "Hello World"
python -m chimera all prime 17 --langs python,go,javascript
```

### `chimera verify [--langs a,b,c] [--core]`

Runs all 17 conformance vectors against each selected language. `--core`
skips `b64` and `sha256`. Missing runtimes are reported as `skip`.

### `chimera langs [--available]`

Lists all 37 languages with availability and extended-operation support.

### `chimera ops`

Lists the 14 operations and which languages implement the extended ones.

### `chimera doctor`

Shows the runtime/compiler detected for each language, useful for diagnosing
`skip` results in `verify`.

### `chimera repl`

Interactive prompt supporting `run`, `all`, `langs`, `ops`, `help`, `quit`.

```text
chimera> run python reverse abcde
  -> edcba
chimera> all palindrom level
  -> consensus...   (typo intentionally ignored)
chimera> quit
```

### `chimera info`

Version, author, language/operation counts, and resolved `langs/` root.

---

## Operation reference

| Op | Argument | Example | Result |
| --- | --- | --- | --- |
| `echo` | text | `Hello World` | `Hello World` |
| `upper` | text | `Hello World` | `HELLO WORLD` |
| `lower` | text | `Hello World` | `hello world` |
| `reverse` | text | `abcdef` | `fedcba` |
| `palindrome` | text | `level` | `true` |
| `rot13` | text | `Hello World` | `Uryyb Jbeyq` |
| `words` | text | ` the quick brown fox ` | `4` |
| `fib` | integer n (0-92) | `10` | `55` |
| `prime` | integer | `17` | `true` |
| `fact` | integer n (0-20) | `10` | `3628800` |
| `sum` | comma-separated ints | `1,2,3,4,5` | `15` |
| `sort` | comma-separated ints | `5,3,9,1` | `1,3,5,9` |
| `b64` | text (extended) | `hello` | `aGVsbG8=` |
| `sha256` | text (extended) | `hello` | `2cf24dba...` |

Numeric limits exist because a few implementations use fixed-width integers:
`fib` supports `n <= 92` and `fact` supports `n <= 20` everywhere.

---

## Environment variable

Set `CHIMERA_HOME` to a directory containing `langs/` if you want the engine
(or the `.exe`) to use a different set of language sources:

```powershell
$env:CHIMERA_HOME = "F:\path\to\Chimera-Polyglot-Engine"
bin\chimera.exe run python echo hi
```
