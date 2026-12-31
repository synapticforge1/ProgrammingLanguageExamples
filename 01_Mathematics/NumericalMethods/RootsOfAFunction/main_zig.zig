// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn f(x: f64) f64 {
    return x * x * x - 3.0 * x * x + 2.0 * x;
}

/// x with six decimals and an exponent of at least two digits: {e} writes 1.000000e0, the shared output has 1.000000e+00.
fn writeExp(w: *std.Io.Writer, x: f64) !void {
    var buf: [64]u8 = undefined;
    const s = try std.fmt.bufPrint(&buf, "{e:.6}", .{x});
    const e = std.mem.indexOfScalar(u8, s, 'e').?;
    const exponent = try std.fmt.parseInt(i32, s[e + 1 ..], 10);
    try w.print("{s}e{c}{d:0>2}", .{ s[0..e], @as(u8, if (exponent < 0) '-' else '+'), @abs(exponent) });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const step: f64 = 1.0e-3;
    var x: f64 = -1.0;
    var s = f(x) > 0.0;

    while (x <= 3.0) : (x += step) {
        const value = f(x);
        if (value == 0.0) {
            try w.writeAll("Root found at ");
            try writeExp(w, x);
            try w.writeByte('\n');
        } else if ((value > 0.0) != s) {
            try w.writeAll("Root found near ");
            try writeExp(w, x);
            try w.writeByte('\n');
        }
        s = value > 0.0;
    }
    try w.flush();
}
