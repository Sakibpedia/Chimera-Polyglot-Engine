#include <algorithm>
#include <cctype>
#include <iostream>
#include <numeric>
#include <sstream>
#include <string>
#include <vector>

static std::string rot13(std::string s) {
    for (char &c : s) {
        if (c >= 'A' && c <= 'Z') c = char('A' + (c - 'A' + 13) % 26);
        else if (c >= 'a' && c <= 'z') c = char('a' + (c - 'a' + 13) % 26);
    }
    return s;
}
static bool prime(long long n) {
    if (n < 2) return false;
    if (n < 4) return true;
    if (n % 2 == 0) return false;
    for (long long i = 3; i * i <= n; i += 2) if (n % i == 0) return false;
    return true;
}
static std::vector<std::string> split(const std::string &s, char d) {
    std::vector<std::string> v; std::stringstream ss(s); std::string p;
    while (std::getline(ss, p, d)) v.push_back(p);
    return v;
}
int main() {
    std::string line;
    if (!std::getline(std::cin, line)) return 0;
    if (!line.empty() && line.back() == '\r') line.pop_back();
    size_t i = line.find(' ');
    std::string op = i == std::string::npos ? line : line.substr(0, i);
    std::string arg = i == std::string::npos ? "" : line.substr(i + 1);
    std::string r;
    if (op == "echo") r = arg;
    else if (op == "upper") { r = arg; for (char &c : r) c = (char)toupper((unsigned char)c); }
    else if (op == "lower") { r = arg; for (char &c : r) c = (char)tolower((unsigned char)c); }
    else if (op == "reverse") { r = arg; std::reverse(r.begin(), r.end()); }
    else if (op == "palindrome") { std::string t = arg; std::reverse(t.begin(), t.end()); r = t == arg ? "true" : "false"; }
    else if (op == "rot13") r = rot13(arg);
    else if (op == "words") { std::stringstream ss(arg); std::string w; int c = 0; while (ss >> w) ++c; r = std::to_string(c); }
    else if (op == "fib") { unsigned long long a = 0, b = 1; int n = std::stoi(arg); for (int k = 0; k < n; ++k) { auto t = a; a = b; b = t + b; } r = std::to_string(a); }
    else if (op == "prime") r = prime(std::stoll(arg)) ? "true" : "false";
    else if (op == "fact") { unsigned long long x = 1; int n = std::stoi(arg); for (int k = 2; k <= n; ++k) x *= (unsigned long long)k; r = std::to_string(x); }
    else if (op == "sum") { long long t = 0; for (auto &p : split(arg, ',')) t += std::stoll(p); r = std::to_string(t); }
    else if (op == "sort") { auto v = split(arg, ','); std::vector<long long> n; for (auto &p : v) n.push_back(std::stoll(p)); std::sort(n.begin(), n.end()); for (size_t k = 0; k < n.size(); ++k) { if (k) r += ","; r += std::to_string(n[k]); } }
    else r = "ERROR: unknown op";
    std::cout << r << std::endl;
    return 0;
}
