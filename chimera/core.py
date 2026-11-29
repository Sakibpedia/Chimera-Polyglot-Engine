"""Operation catalogue and conformance vectors.

Every language module speaks the same tiny line protocol:

    stdin :  OP ARGUMENT\n
    stdout:  RESULT\n

No JSON, no dependencies, no excuses.  The orchestrator is the only part that
needs to be pretty; the language implementations stay minimal and auditable.
"""

CORE_OPS = {
    "echo":       "Return the argument unchanged",
    "upper":      "Upper-case the argument",
    "lower":      "Lower-case the argument",
    "reverse":    "Reverse the argument",
    "palindrome": "Is the argument a palindrome? (true/false)",
    "rot13":      "ROT13 cipher of the argument",
    "words":      "Count whitespace-separated words",
    "fib":        "Nth Fibonacci number (n >= 0)",
    "prime":      "Primality test (true/false)",
    "fact":       "Factorial of n (0 <= n <= 20)",
    "sum":        "Sum comma-separated integers",
    "sort":       "Sort comma-separated integers ascending",
}

EXTENDED_OPS = {
    "b64":    "Base64-encode the UTF-8 argument",
    "sha256": "SHA-256 hex digest of the UTF-8 argument",
}

ALL_OPS = {**CORE_OPS, **EXTENDED_OPS}

# (operation, argument, expected output) - used by `chimera verify`.
VECTORS = [
    ("echo",       "Hello World",  "Hello World"),
    ("upper",      "Hello World",  "HELLO WORLD"),
    ("lower",      "Hello World",  "hello world"),
    ("reverse",    "abcdef",       "fedcba"),
    ("palindrome", "level",        "true"),
    ("palindrome", "hello",        "false"),
    ("rot13",      "Hello World",  "Uryyb Jbeyq"),
    ("words",      " the quick brown fox ", "4"),
    ("fib",        "10",           "55"),
    ("fib",        "0",            "0"),
    ("prime",      "17",           "true"),
    ("prime",      "18",           "false"),
    ("fact",       "10",           "3628800"),
    ("sum",        "1,2,3,4,5",    "15"),
    ("sort",       "5,3,9,1",      "1,3,5,9"),
    ("b64",        "hello",        "aGVsbG8="),
    ("sha256",     "hello",        "2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824"),
]

CORE_VECTORS = [v for v in VECTORS if v[0] in CORE_OPS]
EXT_VECTORS = [v for v in VECTORS if v[0] in EXTENDED_OPS]

EXAMPLE_ARG = {
    "echo": "Hello World", "upper": "Hello World", "lower": "Hello World",
    "reverse": "stressed", "palindrome": "level", "rot13": "Hello World",
    "words": "the quick brown fox", "fib": "10", "prime": "17", "fact": "10",
    "sum": "1,2,3,4,5", "sort": "5,3,9,1", "b64": "hello", "sha256": "hello",
}
