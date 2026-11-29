use std::io::{self, BufRead};

fn rot13(s: &str) -> String {
    s.chars().map(|c| match c {
        'A'..='Z' => ((c as u8 - b'A' + 13) % 26 + b'A') as char,
        'a'..='z' => ((c as u8 - b'a' + 13) % 26 + b'a') as char,
        _ => c,
    }).collect()
}
fn prime(n: u64) -> bool {
    if n < 2 { return false; }
    if n < 4 { return true; }
    if n % 2 == 0 { return false; }
    let mut i = 3;
    while i * i <= n { if n % i == 0 { return false; } i += 2; }
    true
}
fn run(line: &str) -> String {
    let (op, arg) = match line.find(' ') {
        Some(i) => (&line[..i], &line[i+1..]),
        None => (line, ""),
    };
    match op {
        "echo" => arg.to_string(),
        "upper" => arg.to_uppercase(),
        "lower" => arg.to_lowercase(),
        "reverse" => arg.chars().rev().collect(),
        "palindrome" => {
            let r: String = arg.chars().rev().collect();
            if arg == r { "true".into() } else { "false".into() }
        }
        "rot13" => rot13(arg),
        "words" => arg.split_whitespace().count().to_string(),
        "fib" => {
            let n: usize = arg.parse().unwrap_or(0);
            let (mut a, mut b) = (0u128, 1u128);
            for _ in 0..n { let t = a; a = b; b = t + b; }
            a.to_string()
        }
        "prime" => {
            let n: u64 = arg.parse().unwrap_or(0);
            (if prime(n) { "true" } else { "false" }).into()
        }
        "fact" => {
            let n: u32 = arg.parse().unwrap_or(0);
            let mut r = 1u128;
            for i in 2..=n { r *= i as u128; }
            r.to_string()
        }
        "sum" => arg.split(',').map(|x| x.trim().parse::<i64>().unwrap_or(0)).sum::<i64>().to_string(),
        "sort" => {
            let mut v: Vec<i64> = arg.split(',').map(|x| x.trim().parse().unwrap_or(0)).collect();
            v.sort();
            v.iter().map(|x| x.to_string()).collect::<Vec<_>>().join(",")
        }
        _ => "ERROR: unknown op".into(),
    }
}
fn main() {
    let mut line = String::new();
    io::stdin().lock().read_line(&mut line).unwrap();
    let line = line.trim_end_matches(&['\r', '\n'][..]);
    println!("{}", run(line));
}
