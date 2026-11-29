open System
open System.Linq
open System.Numerics
open System.Security.Cryptography
open System.Text

let rot13 (s: string) =
    String.map (fun c ->
        if c >= 'A' && c <= 'Z' then char (int 'A' + (int c - int 'A' + 13) % 26)
        elif c >= 'a' && c <= 'z' then char (int 'a' + (int c - int 'a' + 13) % 26)
        else c) s
let prime (n: int64) =
    if n < 2L then false
    elif n < 4L then true
    elif n % 2L = 0L then false
    else
        let mutable i = 3L
        let mutable ok = true
        while i * i <= n do
            if n % i = 0L then ok <- false
            i <- i + 2L
        ok

let line = Console.ReadLine()
if not (isNull line) then
    let i = line.IndexOf(' ')
    let op = if i < 0 then line else line.Substring(0, i)
    let arg = if i < 0 then "" else line.Substring(i + 1)
    let r =
        match op with
        | "echo" -> arg
        | "upper" -> arg.ToUpperInvariant()
        | "lower" -> arg.ToLowerInvariant()
        | "reverse" -> new string(arg.Reverse().ToArray())
        | "palindrome" -> if arg.SequenceEqual(arg.Reverse()) then "true" else "false"
        | "rot13" -> rot13 arg
        | "words" -> arg.Split([|' '; '\t'; '\r'; '\n'|], StringSplitOptions.RemoveEmptyEntries).Length.ToString()
        | "fib" ->
            let n = Int32.Parse arg
            let mutable a = BigInteger.Zero
            let mutable b = BigInteger.One
            for _ in 1..n do let t = a in a <- b; b <- t + b
            a.ToString()
        | "prime" -> if prime (Int64.Parse arg) then "true" else "false"
        | "fact" ->
            let n = Int32.Parse arg
            let mutable x = BigInteger.One
            for k in 2..n do x <- x * BigInteger(k)
            x.ToString()
        | "sum" -> arg.Split(',').Sum(fun p -> Int64.Parse(p.Trim())).ToString()
        | "sort" -> String.Join(",", arg.Split(',').Select(fun p -> Int32.Parse(p.Trim())).OrderBy(id))
        | "b64" -> Convert.ToBase64String(Encoding.UTF8.GetBytes(arg))
        | "sha256" -> Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(arg))).ToLowerInvariant()
        | _ -> "ERROR: unknown op"
    Console.WriteLine(r)
