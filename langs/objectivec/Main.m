#import <Foundation/Foundation.h>

static NSString *rot13(NSString *s) {
    NSMutableString *o = [NSMutableString stringWithCapacity:s.length];
    for (NSUInteger i = 0; i < s.length; i++) {
        unichar c = [s characterAtIndex:i];
        if (c >= 'A' && c <= 'Z') c = 'A' + (c - 'A' + 13) % 26;
        else if (c >= 'a' && c <= 'z') c = 'a' + (c - 'a' + 13) % 26;
        [o appendFormat:@"%C", c];
    }
    return o;
}
static BOOL prime(long long n) {
    if (n < 2) return NO;
    if (n < 4) return YES;
    if (n % 2 == 0) return NO;
    for (long long i = 3; i * i <= n; i += 2) if (n % i == 0) return NO;
    return YES;
}
int main(void) {
    char buf[16384];
    if (!fgets(buf, sizeof buf, stdin)) return 0;
    NSString *line = [NSString stringWithUTF8String:buf];
    line = [line stringByTrimmingCharactersInSet:[NSCharacterSet newlineCharacterSet]];
    NSRange sp = [line rangeOfString:@" "];
    NSString *op = sp.location == NSNotFound ? line : [line substringToIndex:sp.location];
    NSString *arg = sp.location == NSNotFound ? @"" : [line substringFromIndex:sp.location + 1];
    NSString *r;
    if ([op isEqualToString:@"echo"]) r = arg;
    else if ([op isEqualToString:@"upper"]) r = [arg uppercaseString];
    else if ([op isEqualToString:@"lower"]) r = [arg lowercaseString];
    else if ([op isEqualToString:@"reverse"]) {
        NSMutableString *m = [NSMutableString stringWithCapacity:arg.length];
        for (NSInteger i = arg.length - 1; i >= 0; i--) [m appendFormat:@"%C", [arg characterAtIndex:i]];
        r = m;
    }
    else if ([op isEqualToString:@"palindrome"]) {
        NSMutableString *m = [NSMutableString stringWithCapacity:arg.length];
        for (NSInteger i = arg.length - 1; i >= 0; i--) [m appendFormat:@"%C", [arg characterAtIndex:i]];
        r = [arg isEqualToString:m] ? @"true" : @"false";
    }
    else if ([op isEqualToString:@"rot13"]) r = rot13(arg);
    else if ([op isEqualToString:@"words"]) {
        NSArray *w = [arg componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
        NSUInteger c = 0; for (NSString *x in w) if (x.length > 0) c++;
        r = [NSString stringWithFormat:@"%lu", (unsigned long)c];
    }
    else if ([op isEqualToString:@"fib"]) {
        int n = [arg intValue]; unsigned long long a = 0, b = 1;
        for (int i = 0; i < n; i++) { unsigned long long t = a; a = b; b = t + b; }
        r = [NSString stringWithFormat:@"%llu", a];
    }
    else if ([op isEqualToString:@"prime"]) r = prime([arg longLongValue]) ? @"true" : @"false";
    else if ([op isEqualToString:@"fact"]) {
        int n = [arg intValue]; unsigned long long x = 1;
        for (int i = 2; i <= n; i++) x *= (unsigned long long)i;
        r = [NSString stringWithFormat:@"%llu", x];
    }
    else if ([op isEqualToString:@"sum"]) {
        long long t = 0;
        for (NSString *p in [arg componentsSeparatedByString:@","]) t += [p longLongValue];
        r = [NSString stringWithFormat:@"%lld", t];
    }
    else if ([op isEqualToString:@"sort"]) {
        NSArray *parts = [arg componentsSeparatedByString:@","];
        NSMutableArray *nums = [NSMutableArray array];
        for (NSString *p in parts) [nums addObject:@([p integerValue])];
        [nums sortUsingSelector:@selector(compare:)];
        NSMutableArray *ss = [NSMutableArray array];
        for (NSNumber *v in nums) [ss addObject:[v stringValue]];
        r = [ss componentsJoinedByString:@","];
    }
    else if ([op isEqualToString:@"b64"]) {
        NSData *d = [arg dataUsingEncoding:NSUTF8StringEncoding];
        r = [d base64EncodedStringWithOptions:0];
    }
    else r = @"ERROR: unknown op";
    printf("%s\n", [r UTF8String]);
    return 0;
}
