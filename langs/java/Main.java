import java.io.*;
import java.math.BigInteger;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.*;

public class Main {
    static String rot13(String s) {
        StringBuilder o = new StringBuilder();
        for (char c : s.toCharArray()) {
            if (c >= 'A' && c <= 'Z') o.append((char)('A' + (c - 'A' + 13) % 26));
            else if (c >= 'a' && c <= 'z') o.append((char)('a' + (c - 'a' + 13) % 26));
            else o.append(c);
        }
        return o.toString();
    }
    static String reverse(String s) { return new StringBuilder(s).reverse().toString(); }
    static String fib(int n) {
        BigInteger a = BigInteger.ZERO, b = BigInteger.ONE;
        for (int i = 0; i < n; i++) { BigInteger t = a; a = b; b = t.add(b); }
        return a.toString();
    }
    static boolean prime(long n) {
        if (n < 2) return false;
        if (n < 4) return true;
        if (n % 2 == 0) return false;
        for (long i = 3; i * i <= n; i += 2) if (n % i == 0) return false;
        return true;
    }
    static String fact(int n) {
        BigInteger r = BigInteger.ONE;
        for (int i = 2; i <= n; i++) r = r.multiply(BigInteger.valueOf(i));
        return r.toString();
    }
    static String hex(byte[] b) {
        StringBuilder s = new StringBuilder();
        for (byte x : b) s.append(String.format("%02x", x));
        return s.toString();
    }
    public static void main(String[] args) throws Exception {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8));
        String line = br.readLine();
        if (line == null) return;
        int i = line.indexOf(' ');
        String op = i < 0 ? line : line.substring(0, i);
        String arg = i < 0 ? "" : line.substring(i + 1);
        String r;
        switch (op) {
            case "echo": r = arg; break;
            case "upper": r = arg.toUpperCase(); break;
            case "lower": r = arg.toLowerCase(); break;
            case "reverse": r = reverse(arg); break;
            case "palindrome": r = arg.equals(reverse(arg)) ? "true" : "false"; break;
            case "rot13": r = rot13(arg); break;
            case "words": r = String.valueOf(arg.trim().isEmpty() ? 0 : arg.trim().split("\\s+").length); break;
            case "fib": r = fib(Integer.parseInt(arg)); break;
            case "prime": r = prime(Long.parseLong(arg)) ? "true" : "false"; break;
            case "fact": r = fact(Integer.parseInt(arg)); break;
            case "sum": {
                long t = 0;
                for (String p : arg.split(",")) t += Long.parseLong(p.trim());
                r = String.valueOf(t); break;
            }
            case "sort": {
                List<Integer> v = new ArrayList<>();
                for (String p : arg.split(",")) v.add(Integer.parseInt(p.trim()));
                Collections.sort(v);
                r = v.stream().map(String::valueOf).reduce((a, b) -> a + "," + b).orElse(""); break;
            }
            case "b64": r = Base64.getEncoder().encodeToString(arg.getBytes(StandardCharsets.UTF_8)); break;
            case "sha256": r = hex(MessageDigest.getInstance("SHA-256").digest(arg.getBytes(StandardCharsets.UTF_8))); break;
            default: r = "ERROR: unknown op";
        }
        System.out.println(r);
    }
}
