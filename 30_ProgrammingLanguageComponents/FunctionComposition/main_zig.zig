// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Zig has no closures: compose returns a struct that holds f and g (comptime-known), with a call method.
fn Compose(comptime f: fn (f64) f64, comptime g: fn (f64) f64) type {
    return struct {
        fn call(x: f64) f64 {
            return f(g(x));
        }
    };
}

fn sin(x: f64) f64 {
    return @sin(x);
}
fn asin(x: f64) f64 {
    return std.math.asin(x);
}
fn cos(x: f64) f64 {
    return @cos(x);
}
fn acos(x: f64) f64 {
    return std.math.acos(x);
}
fn cube(x: f64) f64 {
    return std.math.pow(f64, x, 3.0);
}
fn cuberoot(x: f64) f64 {
    return std.math.pow(f64, x, 1.0 / 3.0);
}

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
fn r14(x: f64) f64 {
    var s: f64 = 1.0;
    while (x * s < 1.0e13) s *= 10.0;
    while (x * s >= 1.0e14) s /= 10.0;
    const v = x * s;
    var n = @floor(v);
    const d = v - n;
    if (d > 0.5 or (d == 0.5 and @mod(n, 2.0) == 1.0)) n += 1.0;
    return n / s;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("[{d}, {d}, {d}]\n", .{
        r14(Compose(sin, asin).call(0.5)),
        r14(Compose(cos, acos).call(0.5)),
        r14(Compose(cube, cuberoot).call(0.5)),
    });
    try w.flush();
}
