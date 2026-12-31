// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Each value is rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten); {d} then prints the shortest form.
const std = @import("std");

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

    const pi = 4.0 * std.math.atan(@as(f64, 1.0));
    // Pi / 4 is 45 degrees. All answers should be the same.
    const radians = pi / 4.0;
    const degrees: f64 = 45.0;
    try w.print("Sine: {d} {d}\n", .{ r14(@sin(radians)), r14(@sin(degrees * pi / 180.0)) });
    try w.print("Cosine: {d} {d}\n", .{ r14(@cos(radians)), r14(@cos(degrees * pi / 180.0)) });
    try w.print("Tangent: {d} {d}\n", .{ r14(@tan(radians)), r14(@tan(degrees * pi / 180.0)) });
    var temp = std.math.asin(@sin(radians));
    try w.print("Arcsine: {d} {d}\n", .{ r14(temp), r14(temp * 180.0 / pi) });
    temp = std.math.acos(@cos(radians));
    try w.print("Arccosine: {d} {d}\n", .{ r14(temp), r14(temp * 180.0 / pi) });
    temp = std.math.atan(@tan(radians));
    try w.print("Arctangent: {d} {d}\n", .{ r14(temp), r14(temp * 180.0 / pi) });
    try w.flush();
}
