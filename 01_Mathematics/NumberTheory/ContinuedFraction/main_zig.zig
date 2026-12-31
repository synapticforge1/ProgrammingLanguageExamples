// Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The shared output has 50 decimals, so the fraction is held exactly as P/Q in a small big-number type (128 limbs of 9 decimal digits): backward loop P, Q = b*Q, a*Q + P (temp = b / (a + temp)), then the 50 digits by long division with repeated subtraction, rounded half to even.
const std = @import("std");

const N = 128;
const BASE: i64 = 1000000000;
const Big = [N]i64;
const Frac = struct { a: i64, b: i64 };

fn fromInt(v: i64) Big {
    var r = std.mem.zeroes(Big);
    r[0] = v;
    return r;
}

fn mulSmall(x: Big, k: i64) Big {
    var r: Big = undefined;
    var c: i64 = 0;
    for (0..N) |i| {
        const v = x[i] * k + c;
        r[i] = @mod(v, BASE);
        c = @divTrunc(v, BASE);
    }
    return r;
}

fn add(x: Big, y: Big) Big {
    var r: Big = undefined;
    var c: i64 = 0;
    for (0..N) |i| {
        const v = x[i] + y[i] + c;
        r[i] = @mod(v, BASE);
        c = @divTrunc(v, BASE);
    }
    return r;
}

fn cmp(x: Big, y: Big) i32 {
    var i: usize = N;
    while (i > 0) {
        i -= 1;
        if (x[i] != y[i]) return if (x[i] < y[i]) -1 else 1;
    }
    return 0;
}

fn sub(x: *Big, y: Big) void {
    var borrow: i64 = 0;
    for (0..N) |i| {
        var v = x[i] - y[i] - borrow;
        if (v < 0) {
            v += BASE;
            borrow = 1;
        } else borrow = 0;
        x[i] = v;
    }
}

fn fsqrt2(n: i64) Frac {
    return .{ .a = if (n > 0) 2 else 1, .b = 1 };
}
fn fnapier(n: i64) Frac {
    return .{ .a = if (n > 0) n else 2, .b = if (n > 1) n - 1 else 1 };
}
fn fpi(n: i64) Frac {
    return .{ .a = if (n > 0) 6 else 3, .b = (2 * n - 1) * (2 * n - 1) };
}

fn calc(w: *std.Io.Writer, name: []const u8, f: *const fn (i64) Frac, n: i64) !void {
    var p = fromInt(0);
    var q = fromInt(1);
    var ni = n;
    while (ni >= 1) : (ni -= 1) {
        const c = f(ni);
        const np = mulSmall(q, c.b);
        q = add(mulSmall(q, c.a), p);
        p = np;
    }
    var r = add(mulSmall(q, f(0).a), p);
    var digits: [51]u8 = undefined;
    for (0..51) |k| {
        if (k > 0) r = mulSmall(r, 10);
        var dg: u8 = 0;
        while (cmp(r, q) >= 0) {
            sub(&r, q);
            dg += 1;
        }
        digits[k] = dg;
    }
    const c = cmp(mulSmall(r, 2), q);
    if (c > 0 or (c == 0 and digits[50] % 2 == 1)) {
        var k: usize = 51;
        while (k > 0) {
            k -= 1;
            digits[k] += 1;
            if (digits[k] < 10) break;
            digits[k] = 0;
        }
    }
    try w.print("{s}{d}.", .{ name, digits[0] });
    for (1..51) |k| try w.print("{d}", .{digits[k]});
    try w.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try calc(w, "sqrt(2) ~ ", &fsqrt2, 200);
    try calc(w, "e       ~ ", &fnapier, 200);
    try calc(w, "pi      ~ ", &fpi, 200);
    try w.flush();
}
