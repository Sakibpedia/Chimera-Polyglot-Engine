const std = @import("std");

fn rot13(buf: []u8) void {
    for (buf) |*c| {
        if (c.* >= 'A' and c.* <= 'Z') c.* = 'A' + (c.* - 'A' + 13) % 26
        else if (c.* >= 'a' and c.* <= 'z') c.* = 'a' + (c.* - 'a' + 13) % 26;
    }
}
fn prime(n: u64) bool {
    if (n < 2) return false;
    if (n < 4) return true;
    if (n % 2 == 0) return false;
    var i: u64 = 3;
    while (i * i <= n) : (i += 2) if (n % i == 0) return false;
    return true;
}
fn cmp(_: void, a: i64, b: i64) bool { return a < b; }

pub fn main() !void {
    var inbuf: [16384]u8 = undefined;
    const n = try std.io.getStdIn().reader().read(&inbuf);
    var line = std.mem.trimRight(u8, inbuf[0..n], "\r\n");
    var op: []const u8 = line;
    var arg: []const u8 = "";
    if (std.mem.indexOfScalar(u8, line, ' ')) |p| { op = line[0..p]; arg = line[p+1..]; }

    var work: [16384]u8 = undefined;
    @memcpy(work[0..arg.len], arg);
    var out: [32768]u8 = undefined;
    const w = std.io.getStdOut().writer();

    if (std.mem.eql(u8, op, "echo")) try w.print("{s}\n", .{arg})
    else if (std.mem.eql(u8, op, "upper")) {
        for (work[0..arg.len]) |*c| if (c.* >= 'a' and c.* <= 'z') c.* -= 32;
        try w.print("{s}\n", .{work[0..arg.len]});
    } else if (std.mem.eql(u8, op, "lower")) {
        for (work[0..arg.len]) |*c| if (c.* >= 'A' and c.* <= 'Z') c.* += 32;
        try w.print("{s}\n", .{work[0..arg.len]});
    } else if (std.mem.eql(u8, op, "reverse")) {
        var i: usize = 0;
        while (i < arg.len) : (i += 1) work[i] = arg[arg.len - 1 - i];
        try w.print("{s}\n", .{work[0..arg.len]});
    } else if (std.mem.eql(u8, op, "palindrome")) {
        var ok = true;
        for (arg, 0..) |c, i| if (c != arg[arg.len - 1 - i]) { ok = false; break; };
        try w.print("{s}\n", .{if (ok) "true" else "false"});
    } else if (std.mem.eql(u8, op, "rot13")) {
        rot13(work[0..arg.len]);
        try w.print("{s}\n", .{work[0..arg.len]});
    } else if (std.mem.eql(u8, op, "words")) {
        var count: usize = 0; var inword = false;
        for (arg) |c| {
            const sp = c == ' ' or c == '\t' or c == '\r' or c == '\n';
            if (!sp and !inword) { count += 1; inword = true; }
            if (sp) inword = false;
        }
        try w.print("{d}\n", .{count});
    } else if (std.mem.eql(u8, op, "fib")) {
        const k = std.fmt.parseInt(usize, arg, 10) catch 0;
        var a: u128 = 0; var b: u128 = 1;
        var i: usize = 0;
        while (i < k) : (i += 1) { const t = a; a = b; b = t + b; }
        try w.print("{d}\n", .{a});
    } else if (std.mem.eql(u8, op, "prime")) {
        const k = std.fmt.parseInt(u64, arg, 10) catch 0;
        try w.print("{s}\n", .{if (prime(k)) "true" else "false"});
    } else if (std.mem.eql(u8, op, "fact")) {
        const k = std.fmt.parseInt(u32, arg, 10) catch 0;
        var x: u128 = 1; var i: u32 = 2;
        while (i <= k) : (i += 1) x *= i;
        try w.print("{d}\n", .{x});
    } else if (std.mem.eql(u8, op, "sum")) {
        var it = std.mem.splitScalar(u8, arg, ',');
        var t: i64 = 0;
        while (it.next()) |p| t += std.fmt.parseInt(i64, std.mem.trim(u8, p, " "), 10) catch 0;
        try w.print("{d}\n", .{t});
    } else if (std.mem.eql(u8, op, "sort")) {
        var vals: [4096]i64 = undefined; var cnt: usize = 0;
        var it = std.mem.splitScalar(u8, arg, ',');
        while (it.next()) |p| { if (cnt < vals.len) { vals[cnt] = std.fmt.parseInt(i64, std.mem.trim(u8, p, " "), 10) catch 0; cnt += 1; } }
        std.mem.sort(i64, vals[0..cnt], {}, cmp);
        for (vals[0..cnt], 0..) |v, i| { if (i > 0) try w.writeByte(','); try w.print("{d}", .{v}); }
        try w.writeByte('\n');
    } else try w.print("{s}\n", .{"ERROR: unknown op"});
    _ = &out;
}
