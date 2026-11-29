import Foundation

let line = readLine(strippingNewline: true) ?? ""
let idx = line.firstIndex(of: " ")
let op = idx.map { String(line[..<$0]) } ?? line
let arg = idx.map { String(line[line.index(after: $0)...]) } ?? ""

func rot13(_ s: String) -> String {
    String(s.unicodeScalars.map { c -> Unicode.Scalar in
        let v = c.value
        if v >= 65 && v <= 90 { return Unicode.Scalar(65 + (v - 65 + 13) % 26)! }
        if v >= 97 && v <= 122 { return Unicode.Scalar(97 + (v - 97 + 13) % 26)! }
        return c
    })
}
func prime(_ n: Int64) -> Bool {
    if n < 2 { return false }
    if n < 4 { return true }
    if n % 2 == 0 { return false }
    var i: Int64 = 3
    while i * i <= n { if n % i == 0 { return false }; i += 2 }
    return true
}
var r: String
switch op {
case "echo": r = arg
case "upper": r = arg.uppercased()
case "lower": r = arg.lowercased()
case "reverse": r = String(arg.reversed())
case "palindrome": r = arg == String(arg.reversed()) ? "true" : "false"
case "rot13": r = rot13(arg)
case "words": r = String(arg.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\n" }).count)
case "fib":
    let n = Int(arg) ?? 0
    var a: UInt64 = 0, b: UInt64 = 1
    for _ in 0..<n { let t = a; a = b; b = t &+ b }
    r = String(a)
case "prime": r = prime(Int64(arg) ?? 0) ? "true" : "false"
case "fact":
    let n = Int(arg) ?? 0
    var x: UInt64 = 1
    if n >= 2 { for k in 2...n { x *= UInt64(k) } }
    r = String(x)
case "sum": r = String(arg.split(separator: ",").map { Int64($0.trimmingCharacters(in: .whitespaces)) ?? 0 }.reduce(0, +))
case "sort": r = arg.split(separator: ",").map { Int64($0.trimmingCharacters(in: .whitespaces)) ?? 0 }.sorted().map(String.init).joined(separator: ",")
case "b64": r = Data(arg.utf8).base64EncodedString()
default: r = "ERROR: unknown op"
}
print(r)
