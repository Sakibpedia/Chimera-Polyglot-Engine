import std/[strutils, sequtils, algorithm]

let line = stdin.readLine()
let p = line.find(' ')
let op = if p < 0: line else: line[0 ..< p]
let arg = if p < 0: "" else: line[p + 1 .. ^1]

proc rot13(s: string): string =
  result = newStringOfCap(s.len)
  for c in s:
    if c >= 'A' and c <= 'Z': result.add(char(ord('A') + (ord(c) - ord('A') + 13) mod 26))
    elif c >= 'a' and c <= 'z': result.add(char(ord('a') + (ord(c) - ord('a') + 13) mod 26))
    else: result.add(c)

proc prime(n: int64): bool =
  if n < 2: return false
  if n < 4: return true
  if n mod 2 == 0: return false
  var i = 3'i64
  while i * i <= n:
    if n mod i == 0: return false
    i += 2
  true

var r: string
case op
of "echo": r = arg
of "upper": r = arg.toUpperAscii()
of "lower": r = arg.toLowerAscii()
of "reverse": r = arg.reversed()
of "palindrome": r = if arg == arg.reversed(): "true" else: "false"
of "rot13": r = rot13(arg)
of "words": r = $len(arg.splitWhitespace())
of "fib":
  var a = 0'u64; var b = 1'u64
  let n = parseBiggestInt(arg)
  for _ in 1 .. n: let t = a; a = b; b = t + b
  r = $a
of "prime": r = if prime(parseBiggestInt(arg)): "true" else: "false"
of "fact":
  var x = 1'u64
  let n = parseInt(arg)
  if n >= 2:
    for k in 2 .. n: x *= k.uint64
  r = $x
of "sum":
  var t = 0'i64
  for p in arg.split(','): t += parseBiggestInt(p.strip())
  r = $t
of "sort":
  var v: seq[int] = @[]
  for p in arg.split(','): v.add(parseInt(p.strip()))
  v.sort()
  r = v.join(",")
else: r = "ERROR: unknown op"
echo r
