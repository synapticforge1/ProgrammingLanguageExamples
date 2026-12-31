// Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Fun = *const fn (f64) f64;

fn aitken(func: Fun, p0: f64) f64 {
    const p1 = func(p0);
    const p2 = func(p1);
    const p1m0 = p1 - p0;
    return p0 - p1m0 * p1m0 / (p2 - 2.0 * p1 + p0);
}

/// Null when the tolerance was not met.
fn steffensenAitken(func: Fun, pinit: f64, tol: f64, maxiter: u32) ?f64 {
    var p0 = pinit;
    var p = aitken(func, p0);
    var iter: u32 = 1;
    while (@abs(p - p0) > tol and iter < maxiter) : (iter += 1) {
        p0 = p;
        p = aitken(func, p0);
    }
    // written this way round, a NaN is no answer too
    return if (@abs(p - p0) <= tol) p else null;
}

fn deCasteljau(c0: f64, c1: f64, c2: f64, t: f64) f64 {
    const s = 1.0 - t;
    const c01 = s * c0 + t * c1;
    const c12 = s * c1 + t * c2;
    return s * c01 + t * c12;
}

fn xConvexLeftParabola(t: f64) f64 {
    return deCasteljau(2.0, -8.0, 2.0, t);
}

fn yConvexRightParabola(t: f64) f64 {
    return deCasteljau(1.0, 2.0, 3.0, t);
}

fn implicitEquation(x: f64, y: f64) f64 {
    return 5.0 * x * x + y - 5.0;
}

fn f(t: f64) f64 {
    const x = xConvexLeftParabola(t);
    const y = yConvexRightParabola(t);
    return implicitEquation(x, y) + t;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var t0: f64 = 0.0;
    for (0..11) |_| {
        try w.print("t0 = {d:.1} : ", .{t0});
        if (steffensenAitken(&f, t0, 0.00000001, 1000)) |t| {
            const x = xConvexLeftParabola(t);
            const y = yConvexRightParabola(t);
            if (@abs(implicitEquation(x, y)) <= 0.000001) {
                try w.print("intersection at ({d:.10}, {d:.10})\n", .{ x, y });
            } else {
                try w.print("spurious solution\n", .{});
            }
        } else {
            try w.print("no answer\n", .{});
        }
        t0 += 0.1;
    }
    try w.flush();
}
