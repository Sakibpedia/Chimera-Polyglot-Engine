#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

static void rot13(char *s) {
    for (; *s; ++s) {
        if (*s >= 'A' && *s <= 'Z') *s = (char)('A' + (*s - 'A' + 13) % 26);
        else if (*s >= 'a' && *s <= 'z') *s = (char)('a' + (*s - 'a' + 13) % 26);
    }
}
static void rev(char *s) {
    size_t n = strlen(s);
    for (size_t i = 0; i < n/2; ++i) { char t = s[i]; s[i] = s[n-1-i]; s[n-1-i] = t; }
}
static int cmpint(const void *a, const void *b) {
    long x = *(const long*)a, y = *(const long*)b;
    return (x > y) - (x < y);
}
static int isprime(long long n) {
    if (n < 2) return 0;
    if (n < 4) return 1;
    if (n % 2 == 0) return 0;
    for (long long i = 3; i * i <= n; i += 2) if (n % i == 0) return 0;
    return 1;
}
int main(void) {
    char line[16384], argbuf[16384], out[32768];
    if (!fgets(line, sizeof line, stdin)) return 0;
    size_t n = strlen(line);
    while (n && (line[n-1] == '\n' || line[n-1] == '\r')) line[--n] = 0;
    char *sp = strchr(line, ' ');
    char *op = line, *arg = "";
    if (sp) { *sp = 0; arg = sp + 1; }
    strcpy(argbuf, arg);
    if (!strcmp(op, "echo")) snprintf(out, sizeof out, "%s", arg);
    else if (!strcmp(op, "upper")) { for (char *p = argbuf; *p; ++p) *p = (char)toupper((unsigned char)*p); snprintf(out, sizeof out, "%s", argbuf); }
    else if (!strcmp(op, "lower")) { for (char *p = argbuf; *p; ++p) *p = (char)tolower((unsigned char)*p); snprintf(out, sizeof out, "%s", argbuf); }
    else if (!strcmp(op, "reverse")) { rev(argbuf); snprintf(out, sizeof out, "%s", argbuf); }
    else if (!strcmp(op, "palindrome")) { char t[16384]; strcpy(t, argbuf); rev(t); snprintf(out, sizeof out, "%s", strcmp(t, argbuf) == 0 ? "true" : "false"); }
    else if (!strcmp(op, "rot13")) { rot13(argbuf); snprintf(out, sizeof out, "%s", argbuf); }
    else if (!strcmp(op, "words")) { int c = 0; char *p = argbuf; while (*p) { while (*p && isspace((unsigned char)*p)) ++p; if (*p) ++c; while (*p && !isspace((unsigned char)*p)) ++p; } snprintf(out, sizeof out, "%d", c); }
    else if (!strcmp(op, "fib")) { unsigned long long a = 0, b = 1; int k = atoi(arg); for (int i = 0; i < k; ++i) { unsigned long long t = a; a = b; b = t + b; } snprintf(out, sizeof out, "%llu", a); }
    else if (!strcmp(op, "prime")) snprintf(out, sizeof out, "%s", isprime(atoll(arg)) ? "true" : "false");
    else if (!strcmp(op, "fact")) { unsigned long long r = 1; int k = atoi(arg); for (int i = 2; i <= k; ++i) r *= (unsigned long long)i; snprintf(out, sizeof out, "%llu", r); }
    else if (!strcmp(op, "sum")) { long long t = 0; char *p = strtok(argbuf, ","); while (p) { t += atoll(p); p = strtok(NULL, ","); } snprintf(out, sizeof out, "%lld", t); }
    else if (!strcmp(op, "sort")) { long v[4096]; int n2 = 0; char *p = strtok(argbuf, ","); while (p && n2 < 4096) { v[n2++] = atol(p); p = strtok(NULL, ","); } qsort(v, (size_t)n2, sizeof(long), cmpint); out[0] = 0; for (int i = 0; i < n2; ++i) { char b[32]; snprintf(b, sizeof b, "%s%ld", i ? "," : "", v[i]); strcat(out, b); } }
    else snprintf(out, sizeof out, "%s", "ERROR: unknown op");
    printf("%s\n", out);
    return 0;
}
