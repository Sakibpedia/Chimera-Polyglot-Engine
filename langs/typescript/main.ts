function rot13(s: string): string {
  return s.replace(/[A-Za-z]/g, (c: string) => {
    const b = c.charCodeAt(0);
    const base = b < 91 ? 65 : 97;
    return String.fromCharCode(base + (b - base + 13) % 26);
  });
}
function fib(n: number): string {
  let a = 0n, b = 1n;
  for (let i = 0; i < n; i++) [a, b] = [b, a + b];
  return a.toString();
}
function prime(n: number): boolean {
  if (n < 2) return false;
  if (n < 4) return true;
  if (n % 2 === 0) return false;
  for (let i = 3; i * i <= n; i += 2) if (n % i === 0) return false;
  return true;
}
function fact(n: bigint): string {
  let r = 1n;
  for (let i = 2n; i <= n; i++) r *= i;
  return r.toString();
}
function run(line: string): string {
  const i = line.indexOf(' ');
  const op = i < 0 ? line : line.slice(0, i);
  const arg = i < 0 ? '' : line.slice(i + 1);
  const rev = (s: string) => s.split('').reverse().join('');
  switch (op) {
    case 'echo': return arg;
    case 'upper': return arg.toUpperCase();
    case 'lower': return arg.toLowerCase();
    case 'reverse': return rev(arg);
    case 'palindrome': return arg === rev(arg) ? 'true' : 'false';
    case 'rot13': return rot13(arg);
    case 'words': return String(arg.trim() === '' ? 0 : arg.trim().split(/\s+/).length);
    case 'fib': return fib(parseInt(arg, 10));
    case 'prime': return prime(parseInt(arg, 10)) ? 'true' : 'false';
    case 'fact': return fact(BigInt(arg));
    case 'sum': return String(arg.split(',').reduce((a, b) => a + Number(b), 0));
    case 'sort': return arg.split(',').map(Number).sort((a, b) => a - b).join(',');
    case 'b64': return Buffer.from(arg, 'utf8').toString('base64');
    case 'sha256': return require('crypto').createHash('sha256').update(arg, 'utf8').digest('hex');
    default: return 'ERROR: unknown op';
  }
}
const readline = require('readline');
const rl = readline.createInterface({ input: process.stdin, terminal: false });
rl.on('line', (line: string) => { process.stdout.write(run(line) + '\n'); rl.close(); });
