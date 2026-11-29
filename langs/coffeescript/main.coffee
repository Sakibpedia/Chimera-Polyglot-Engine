crypto = require 'crypto'

rot13 = (s) -> s.replace /[A-Za-z]/g, (c) ->
  b = c.charCodeAt 0
  base = if b < 91 then 65 else 97
  String.fromCharCode base + (b - base + 13) % 26

prime = (n) ->
  return false if n < 2
  return true if n < 4
  return false if n % 2 is 0
  i = 3
  while i * i <= n
    return false if n % i is 0
    i += 2
  true

readline = require 'readline'
rl = readline.createInterface input: process.stdin, terminal: false
rl.on 'line', (line) ->
  i = line.indexOf ' '
  op = if i < 0 then line else line[0...i]
  arg = if i < 0 then '' else line[i+1..]
  rev = (s) -> s.split('').reverse().join ''
  r = switch op
    when 'echo' then arg
    when 'upper' then arg.toUpperCase()
    when 'lower' then arg.toLowerCase()
    when 'reverse' then rev arg
    when 'palindrome' then if arg is rev(arg) then 'true' else 'false'
    when 'rot13' then rot13 arg
    when 'words' then String(if arg.trim() is '' then 0 else arg.trim().split(/\s+/).length)
    when 'fib'
      n = parseInt arg, 10
      a = 0n; b = 1n
      for k in [0...n] then [a, b] = [b, a + b]
      a.toString()
    when 'prime' then if prime(parseInt arg, 10) then 'true' else 'false'
    when 'fact'
      a = 1n
      for k in [2..parseInt(arg, 10)] when k >= 2 then a *= BigInt(k)
      a.toString()
    when 'sum' then String(arg.split(',').reduce ((a, b) -> a + Number(b)), 0)
    when 'sort' then arg.split(',').map(Number).sort((a, b) -> a - b).join ','
    when 'b64' then Buffer.from(arg, 'utf8').toString 'base64'
    when 'sha256' then crypto.createHash('sha256').update(arg, 'utf8').digest 'hex'
    else 'ERROR: unknown op'
  process.stdout.write r + '\n'
  rl.close()
