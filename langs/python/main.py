import sys, base64, hashlib

def rot13(s):
    o = []
    for ch in s:
        c = ord(ch)
        if 65 <= c <= 90:   o.append(chr(65 + (c - 65 + 13) % 26))
        elif 97 <= c <= 122: o.append(chr(97 + (c - 97 + 13) % 26))
        else: o.append(ch)
    return ''.join(o)

def fib(n):
    a, b = 0, 1
    for _ in range(n):
        a, b = b, a + b
    return str(a)

def prime(n):
    if n < 2: return False
    if n < 4: return True
    if n % 2 == 0: return False
    i = 3
    while i * i <= n:
        if n % i == 0: return False
        i += 2
    return True

def fact(n):
    r = 1
    for i in range(2, n + 1): r *= i
    return str(r)

def main():
    line = sys.stdin.readline().rstrip('\r\n')
    i = line.find(' ')
    op, arg = (line, '') if i < 0 else (line[:i], line[i+1:])
    if   op == 'echo':       r = arg
    elif op == 'upper':      r = arg.upper()
    elif op == 'lower':      r = arg.lower()
    elif op == 'reverse':    r = arg[::-1]
    elif op == 'palindrome': r = 'true' if arg == arg[::-1] else 'false'
    elif op == 'rot13':      r = rot13(arg)
    elif op == 'words':      r = str(len(arg.split()))
    elif op == 'fib':        r = fib(int(arg))
    elif op == 'prime':      r = 'true' if prime(int(arg)) else 'false'
    elif op == 'fact':       r = fact(int(arg))
    elif op == 'sum':        r = str(sum(int(x) for x in arg.split(',')))
    elif op == 'sort':       r = ','.join(str(x) for x in sorted(int(x) for x in arg.split(',')))
    elif op == 'b64':        r = base64.b64encode(arg.encode('utf-8')).decode('ascii')
    elif op == 'sha256':     r = hashlib.sha256(arg.encode('utf-8')).hexdigest()
    else: r = 'ERROR: unknown op'
    print(r)

main()
