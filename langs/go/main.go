package main

import (
    "bufio"
    "crypto/sha256"
    "encoding/base64"
    "encoding/hex"
    "fmt"
    "math/big"
    "os"
    "strconv"
    "strings"
)

func rot13(s string) string {
    b := []byte(s)
    for i, c := range b {
        switch {
        case c >= 'A' && c <= 'Z':
            b[i] = 'A' + (c-'A'+13)%26
        case c >= 'a' && c <= 'z':
            b[i] = 'a' + (c-'a'+13)%26
        }
    }
    return string(b)
}

func main() {
    sc := bufio.NewScanner(os.Stdin)
    if !sc.Scan() { return }
    line := sc.Text()
    op, arg := line, ""
    if i := strings.IndexByte(line, ' '); i >= 0 { op, arg = line[:i], line[i+1:] }
    rev := func(s string) string {
        r := []rune(s)
        for i, j := 0, len(r)-1; i < j; i, j = i+1, j-1 { r[i], r[j] = r[j], r[i] }
        return string(r)
    }
    var out string
    switch op {
    case "echo": out = arg
    case "upper": out = strings.ToUpper(arg)
    case "lower": out = strings.ToLower(arg)
    case "reverse": out = rev(arg)
    case "palindrome":
        if arg == rev(arg) { out = "true" } else { out = "false" }
    case "rot13": out = rot13(arg)
    case "words": out = strconv.Itoa(len(strings.Fields(arg)))
    case "fib":
        n, _ := strconv.Atoi(arg)
        a, b := big.NewInt(0), big.NewInt(1)
        for i := 0; i < n; i++ { a, b = b, new(big.Int).Add(a, b) }
        out = a.String()
    case "prime":
        n, _ := strconv.ParseInt(arg, 10, 64)
        ok := false
        if n < 2 { ok = false } else if n < 4 { ok = true } else if n%2 == 0 { ok = false } else {
            ok = true
            for i := int64(3); i*i <= n; i += 2 { if n%i == 0 { ok = false; break } }
        }
        out = strconv.FormatBool(ok)
    case "fact":
        n, _ := strconv.Atoi(arg)
        r := big.NewInt(1)
        for i := 2; i <= n; i++ { r.Mul(r, big.NewInt(int64(i))) }
        out = r.String()
    case "sum":
        t := 0
        for _, p := range strings.Split(arg, ",") { v, _ := strconv.Atoi(strings.TrimSpace(p)); t += v }
        out = strconv.Itoa(t)
    case "sort":
        var v []int
        for _, p := range strings.Split(arg, ",") { x, _ := strconv.Atoi(strings.TrimSpace(p)); v = append(v, x) }
        sortInts(v)
        ss := make([]string, len(v))
        for i, x := range v { ss[i] = strconv.Itoa(x) }
        out = strings.Join(ss, ",")
    case "b64": out = base64.StdEncoding.EncodeToString([]byte(arg))
    case "sha256":
        h := sha256.Sum256([]byte(arg))
        out = hex.EncodeToString(h[:])
    default: out = "ERROR: unknown op"
    }
    fmt.Println(out)
}

func sortInts(v []int) {
    for i := 1; i < len(v); i++ {
        for j := i; j > 0 && v[j] < v[j-1]; j-- { v[j], v[j-1] = v[j-1], v[j] }
    }
}
