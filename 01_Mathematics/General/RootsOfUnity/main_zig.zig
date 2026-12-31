// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
fn r14(x: f64) f64 {
    const neg = x < 0;
    const a = @abs(x);
    var s: f64 = 1.0;
    while (a * s < 1.0e13) s *= 10.0;
    while (a * s >= 1.0e14) s /= 10.0;
    const v = a * s;
    var n = @floor(v);
    const d = v - n;
    if (d > 0.5 or (d == 0.5 and @mod(n, 2.0) == 1.0)) n += 1.0;
    const out = n / s;
    return if (neg) -out else out;
}

// the shortest form of the rounded value, with ".0" on a whole number (Python's repr)
fn fmt(x: f64, buf: []u8) []const u8 {
    const s = std.fmt.bufPrint(buf, "{d}", .{r14(x)}) catch unreachable;
    if (std.mem.indexOfScalar(u8, s, '.') == null) {
        buf[s.len] = '.';
        buf[s.len + 1] = '0';
        return buf[0 .. s.len + 2];
    }
    return s;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var b1: [64]u8 = undefined;
    var b2: [64]u8 = undefined;
    var n: usize = 1;
    while (n <= 5) : (n += 1) {
        try w.writeAll("[1");
        var k: usize = 1;
        while (k < n) : (k += 1) {
            const a = @as(f64, @floatFromInt(k * 2)) * std.math.pi / @as(f64, @floatFromInt(n));
            var r = @cos(a);
            var i = @sin(a);
            if (@abs(r) < 1e-6) r = 0.0;
            if (@abs(i) < 1e-6) i = 0.0;
            if (i == 0.0) {
                try w.print(", {s}", .{fmt(r, &b1)});
            } else if (r == 0.0) {
                try w.print(", {s}i", .{fmt(i, &b1)});
            } else {
                try w.print(", {s} + {s}i", .{ fmt(r, &b1), fmt(i, &b2) });
            }
        }
        try w.writeAll("]\n");
    }
    try w.flush();
}
