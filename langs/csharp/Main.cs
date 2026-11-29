using System;
using System.Linq;
using System.Numerics;
using System.Security.Cryptography;
using System.Text;

class Program {
    static string Rot13(string s) => new string(s.Select(c =>
        c >= 'A' && c <= 'Z' ? (char)('A' + (c - 'A' + 13) % 26) :
        c >= 'a' && c <= 'z' ? (char)('a' + (c - 'a' + 13) % 26) : c).ToArray());
    static bool Prime(long n) {
        if (n < 2) return false;
        if (n < 4) return true;
        if (n % 2 == 0) return false;
        for (long i = 3; i * i <= n; i += 2) if (n % i == 0) return false;
        return true;
    }
    static void Main() {
        string line = Console.ReadLine();
        if (line == null) return;
        int i = line.IndexOf(' ');
        string op = i < 0 ? line : line.Substring(0, i);
        string arg = i < 0 ? "" : line.Substring(i + 1);
        string r;
        switch (op) {
            case "echo": r = arg; break;
            case "upper": r = arg.ToUpperInvariant(); break;
            case "lower": r = arg.ToLowerInvariant(); break;
            case "reverse": r = new string(arg.Reverse().ToArray()); break;
            case "palindrome": r = arg.SequenceEqual(arg.Reverse()) ? "true" : "false"; break;
            case "rot13": r = Rot13(arg); break;
            case "words": r = arg.Split(new[]{' ','\t','\r','\n'}, StringSplitOptions.RemoveEmptyEntries).Length.ToString(); break;
            case "fib": {
                int n = int.Parse(arg); BigInteger a = 0, b = 1;
                for (int k = 0; k < n; k++) { var t = a; a = b; b = t + b; }
                r = a.ToString(); break;
            }
            case "prime": r = Prime(long.Parse(arg)) ? "true" : "false"; break;
            case "fact": {
                int n = int.Parse(arg); BigInteger x = 1;
                for (int k = 2; k <= n; k++) x *= k;
                r = x.ToString(); break;
            }
            case "sum": r = arg.Split(',').Sum(p => long.Parse(p.Trim())).ToString(); break;
            case "sort": r = string.Join(",", arg.Split(',').Select(p => int.Parse(p.Trim())).OrderBy(x => x)); break;
            case "b64": r = Convert.ToBase64String(Encoding.UTF8.GetBytes(arg)); break;
            case "sha256": r = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(arg))).ToLowerInvariant(); break;
            default: r = "ERROR: unknown op"; break;
        }
        Console.WriteLine(r);
    }
}
