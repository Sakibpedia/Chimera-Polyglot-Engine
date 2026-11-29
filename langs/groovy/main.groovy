import java.security.MessageDigest
import java.util.Base64

def line = System.in.newReader().readLine()
if (line == null) return
def i = line.indexOf(' ')
def op = i < 0 ? line : line.substring(0, i)
def arg = i < 0 ? '' : line.substring(i + 1)

def rot13 = { String s ->
    s.collect { c ->
        if (c >= 'A' && c <= 'Z') (char)('A' + (c - 'A' + 13) % 26)
        else if (c >= 'a' && c <= 'z') (char)('a' + (c - 'a' + 13) % 26)
        else c
    }.join()
}
def prime = { long n ->
    if (n < 2) return false
    if (n < 4) return true
    if (n % 2 == 0) return false
    for (long k = 3; k * k <= n; k += 2) if (n % k == 0) return false
    true
}
def r
switch (op) {
    case 'echo': r = arg; break
    case 'upper': r = arg.toUpperCase(); break
    case 'lower': r = arg.toLowerCase(); break
    case 'reverse': r = arg.reverse(); break
    case 'palindrome': r = arg == arg.reverse() ? 'true' : 'false'; break
    case 'rot13': r = rot13(arg); break
    case 'words': r = String.valueOf(arg.trim().split(/\s+/).findAll { it }.size()); break
    case 'fib':
        def a = 0G, b = 1G
        (1..arg.toInteger()).each { def t = a; a = b; b = t + b }
        r = a.toString(); break
    case 'prime': r = prime(arg.toLong()) ? 'true' : 'false'; break
    case 'fact':
        def x = 1G
        (2..arg.toInteger()).each { x *= it }
        r = x.toString(); break
    case 'sum': r = arg.split(',').collect { it.trim().toInteger() }.sum().toString(); break
    case 'sort': r = arg.split(',').collect { it.trim().toInteger() }.sort().join(','); break
    case 'b64': r = Base64.encoder.encodeToString(arg.getBytes('UTF-8')); break
    case 'sha256': r = MessageDigest.getInstance('SHA-256').digest(arg.getBytes('UTF-8')).collect { String.format('%02x', it) }.join(); break
    default: r = 'ERROR: unknown op'
}
println r
