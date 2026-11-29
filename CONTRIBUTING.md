# Contributing to CHIMERA

## Add a new language

1. Create `langs/<id>/` with one self-contained program implementing all 12 core
   operations. Optionally implement `b64` and/or `sha256`.
2. Follow the protocol exactly:
   - read one line: `OP ARG` (separator is the first space)
   - write one line: the result
   - booleans lowercase `true` / `false`
   - unknown op -> print `ERROR: unknown op` and exit non-zero
3. Match these outputs for the conformance vectors:
   `rot13("Hello World") = Uryyb Jbeyq`, `fib(10) = 55`, `fact(10) = 3628800`,
   `words(" the quick brown fox ") = 4`, `sort("5,3,9,1") = 1,3,5,9`.
4. Add a `Language(...)` entry to `_SPECS` in `chimera/registry.py`, including
   `run`, `probe`, optional `build`/`artifact`, and `ext`.
5. If the language needs a project file (Cargo, csproj, etc.), add it in the
   same directory.
6. Verify: `python -m chimera verify --langs <id>`.
7. Update the language list in `README.md`.

## Style

- Keep leaf modules dependency-free and under ~150 lines.
- Prefer clear imperative code over clever one-liners.
- Use `test -` style names only in Python tests; language files are named
  `main.*` or `Main.*` consistently with their ecosystem.

## Tests

```powershell
python -m pytest -q
python -m chimera verify
```

Pull requests are welcome for new languages, bug fixes, better docs, and media.
