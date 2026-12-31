// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const LIMIT = 1000;

fn isPrime(n: u32) bool {
    if (n < 2) return false;
    if (n % 2 == 0) return n == 2;
    if (n % 3 == 0) return n == 3;
    var d: u32 = 5;
    while (d * d <= n) {
        if (n % d == 0) return false;
        d += 2;
        if (n % d == 0) return false;
        d += 4;
    }
    return true;
}

fn eligibleDivisors(n: u32, divs: []u32) usize {
    if (n < 1) return 0;
    var c: usize = 0;
    const k: u32 = if (n % 2 != 0) 2 else 1;
    var i: u32 = k + 1;
    while (i * i <= n) : (i += k) {
        if (n % i == 0) {
            divs[c] = i;
            c += 1;
            const j = n / i;
            if (j != i) {
                divs[c] = j;
                c += 1;
            }
        }
    }
    if (c > 1) std.mem.sort(u32, divs[0..c], {}, std.sort.asc(u32));
    return c;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("Calmo numbers under 1,000:\n", .{});
    try w.print("Number  Eligible divisors           Partial sums\n", .{});
    try w.print("------------------------------------------------\n", .{});
    var ed: [64]u32 = undefined;
    var ps: [32]u32 = undefined;
    var i: u32 = 2;
    while (i < LIMIT) : (i += 1) {
        const edc = eligibleDivisors(i, &ed);
        if (edc == 0 or edc % 3 != 0) continue;
        var isCalmo = true;
        var psc: usize = 0;
        var j: usize = 0;
        while (j < edc) : (j += 3) {
            const sum = ed[j] + ed[j + 1] + ed[j + 2];
            if (!isPrime(sum)) {
                isCalmo = false;
                break;
            }
            ps[psc] = sum;
            psc += 1;
        }
        if (isCalmo) {
            try w.print("{d:>3}     [", .{i});
            for (ed[0..edc], 0..) |v, idx| {
                if (idx > 0) try w.print(", ", .{});
                try w.print("{d}", .{v});
            }
            try w.print("]  \t[", .{});
            for (ps[0..psc], 0..) |v, idx| {
                if (idx > 0) try w.print(", ", .{});
                try w.print("{d}", .{v});
            }
            try w.print("]\n", .{});
        }
    }
    try w.flush();
}
