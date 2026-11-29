import 'dart:convert';
import 'dart:io';

String rot13(String s) => String.fromCharCodes(s.runes.map((c) {
  if (c >= 65 && c <= 90) return 65 + (c - 65 + 13) % 26;
  if (c >= 97 && c <= 122) return 97 + (c - 97 + 13) % 26;
  return c;
}));
bool prime(int n) {
  if (n < 2) return false;
  if (n < 4) return true;
  if (n % 2 == 0) return false;
  for (int i = 3; i * i <= n; i += 2) if (n % i == 0) return false;
  return true;
}
void main() {
  String? line = stdin.readLineSync();
  if (line == null) return;
  int i = line.indexOf(' ');
  String op = i < 0 ? line : line.substring(0, i);
  String arg = i < 0 ? '' : line.substring(i + 1);
  String r;
  switch (op) {
    case 'echo': r = arg; break;
    case 'upper': r = arg.toUpperCase(); break;
    case 'lower': r = arg.toLowerCase(); break;
    case 'reverse': r = String(arg.split('').reversed().join()); break;
    case 'palindrome': r = arg == String(arg.split('').reversed().join()) ? 'true' : 'false'; break;
    case 'rot13': r = rot13(arg); break;
    case 'words': r = arg.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length.toString(); break;
    case 'fib': {
      int n = int.tryParse(arg) ?? 0;
      BigInt a = BigInt.zero, b = BigInt.one;
      for (int k = 0; k < n; k++) { var t = a; a = b; b = t + b; }
      r = a.toString(); break;
    }
    case 'prime': r = prime(int.tryParse(arg) ?? 0) ? 'true' : 'false'; break;
    case 'fact': {
      int n = int.tryParse(arg) ?? 0;
      var x = BigInt.one;
      for (int k = 2; k <= n; k++) x *= BigInt.from(k);
      r = x.toString(); break;
    }
    case 'sum': r = arg.split(',').map((p) => int.tryParse(p.trim()) ?? 0).reduce((a, b) => a + b).toString(); break;
    case 'sort': {
      var v = arg.split(',').map((p) => int.tryParse(p.trim()) ?? 0).toList()..sort();
      r = v.join(','); break;
    }
    case 'b64': r = base64.encode(utf8.encode(arg)); break;
    default: r = 'ERROR: unknown op';
  }
  print(r);
}
