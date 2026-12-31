// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");
const pi = std.math.pi;

fn normalize(angle: f64, n: f64) f64 {
    var a = angle;
    while (a <= -n) a += n;
    while (a >= n) a -= n;
    return a;
}

fn normalizeDeg(a: f64) f64 { return normalize(a, 360); }
fn normalizeGrad(a: f64) f64 { return normalize(a, 400); }
fn normalizeMil(a: f64) f64 { return normalize(a, 6400); }
fn normalizeRad(a: f64) f64 { return normalize(a, 2 * pi); }
fn degToGrad(a: f64) f64 { return a * 10 / 9; }
fn degToMil(a: f64) f64 { return a * 160 / 9; }
fn degToRad(a: f64) f64 { return a * pi / 180; }
fn gradToDeg(a: f64) f64 { return a * 9 / 10; }
fn gradToMil(a: f64) f64 { return a * 16; }
fn gradToRad(a: f64) f64 { return a * pi / 200; }
fn milToDeg(a: f64) f64 { return a * 9 / 160; }
fn milToGrad(a: f64) f64 { return a / 16; }
fn milToRad(a: f64) f64 { return a * pi / 3200; }
fn radToDeg(a: f64) f64 { return a * 180 / pi; }
fn radToGrad(a: f64) f64 { return a * 200 / pi; }
fn radToMil(a: f64) f64 { return a * 3200 / pi; }
fn identity(a: f64) f64 { return a; }

// Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
// double, its exact error e comes from Dekker's two-product (no fma needed).
fn fmt(x: f64, buf: []u8) []const u8 {
    const a = @abs(x);
    const p = a * 10000.0;
    const c = 134217729.0 * a;
    const ah = c - (c - a);
    const al = a - ah;
    const e = (ah * 10000.0 - p) + al * 10000.0;
    const r = @floor(p);
    const t = (p - r) - 0.5;
    var n: u64 = @intFromFloat(r);
    if (t > 0 or (t == 0 and e > 0)) {
        n += 1;
    } else if (t == 0 and e == 0 and n % 2 == 1) {
        n += 1;
    }
    var fb: [4]u8 = undefined;
    _ = std.fmt.bufPrint(&fb, "{d:0>4}", .{n % 10000}) catch unreachable;
    var len: usize = 4;
    while (len > 1 and fb[len - 1] == '0') len -= 1;
    return std.fmt.bufPrint(buf, "{s}{d}.{s}", .{ if (x < 0) "-" else "", n / 10000, fb[0..len] }) catch unreachable;
}

fn cell(w: *std.Io.Writer, s: []const u8, last: bool) !void {
    try w.writeAll(s);
    if (last) {
        try w.writeAll("\n");
    } else {
        var i: usize = s.len;
        while (i < 16) : (i += 1) try w.writeAll(" ");
    }
}

pub fn main(init: std.process.Init) !void {
    var obuf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &obuf);
    const w = &fw.interface;
    const angles = [_]f64{ -2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 399, 6399, 1000000 };
    const names = [_][]const u8{ "Degrees", "Gradians", "Mils", "Radians" };
    const normal = [_]*const fn (f64) f64{ normalizeDeg, normalizeGrad, normalizeMil, normalizeRad };
    const convert = [4][4]*const fn (f64) f64{
        .{ identity, degToGrad, degToMil, degToRad },
        .{ gradToDeg, identity, gradToMil, gradToRad },
        .{ milToDeg, milToGrad, identity, milToRad },
        .{ radToDeg, radToGrad, radToMil, identity },
    };
    const heads = [_][]const u8{ "Angle", "Normalized", "Unit", "Degrees", "Gradians", "Mils", "Radians" };
    for (heads, 0..) |h, k| try cell(w, h, k == 6);
    var buf: [64]u8 = undefined;
    for (angles) |angle| {
        for (0..4) |i| {
            const n = normal[i](angle);
            try cell(w, fmt(angle, &buf), false);
            try cell(w, fmt(n, &buf), false);
            try cell(w, names[i], false);
            for (0..4) |j| try cell(w, fmt(convert[i][j](n), &buf), j == 3);
        }
    }
    try w.flush();
}
