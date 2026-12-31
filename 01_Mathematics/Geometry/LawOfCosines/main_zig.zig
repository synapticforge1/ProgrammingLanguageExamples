// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Triple = [3]i32;

fn isqrt(n: i32) i32 {
    var r: i32 = @intFromFloat(@sqrt(@as(f64, @floatFromInt(n))));
    while (r * r > n) r -= 1;
    while ((r + 1) * (r + 1) <= n) r += 1;
    return r;
}

fn less(_: void, x: Triple, y: Triple) bool {
    return std.mem.order(i32, &x, &y) == .lt;
}

/// Fills out with the sorted triples of sides 1..n with a*a + b*b + coeff*a*b == c*c (a <= b <= c) and returns how many.
fn triples(n: i32, coeff: i32, out: []Triple) usize {
    var count: usize = 0;
    var a: i32 = 1;
    while (a <= n) : (a += 1) {
        var b: i32 = 1;
        while (b <= a) : (b += 1) {
            const c2 = a * a + b * b + coeff * a * b;
            const c = isqrt(c2);
            if (c <= n and c * c == c2) {
                var t: Triple = .{ a, b, c };
                std.mem.sort(i32, &t, {}, std.sort.asc(i32));
                out[count] = t;
                count += 1;
            }
        }
    }
    std.mem.sort(Triple, out[0..count], {}, less);
    return count;
}

/// The 60 degree triples for sides 1..n, counted without keeping them (not all sides equal).
fn countNotAllEqual(n: i32) u32 {
    var count: u32 = 0;
    var a: i32 = 1;
    while (a <= n) : (a += 1) {
        var b: i32 = 1;
        while (b <= a) : (b += 1) {
            const c2 = a * a + b * b - a * b;
            const c = isqrt(c2);
            if (c <= n and c * c == c2 and !(a == b and b == c)) count += 1;
        }
    }
    return count;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("Integer triangular triples for sides 1..13:\n", .{});
    const angles = [_]u32{ 90, 60, 120 };
    const coeffs = [_]i32{ 0, -1, 1 };
    var found: [64]Triple = undefined;
    for (angles, coeffs) |angle, coeff| {
        const count = triples(13, coeff, &found);
        try w.print("  {d:>3} degrees has {d} solutions:\n    [", .{ angle, count });
        for (found[0..count], 0..) |t, i| {
            try w.print("{s}({d}, {d}, {d})", .{ if (i == 0) "" else ", ", t[0], t[1], t[2] });
        }
        try w.print("]\n", .{});
    }
    try w.print("Extra credit: {d}\n", .{countNotAllEqual(10000)});
    try w.flush();
}
