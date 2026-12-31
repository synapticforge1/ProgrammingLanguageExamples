// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A complex number is a (real, imaginary) pair of f64, as Zig has no complex type.
const std = @import("std");

fn isint(re: f64, im: f64) bool {
    return im == 0 and std.math.isFinite(re) and re == @floor(re);
}

fn py(b: bool) []const u8 {
    return if (b) "True" else "False";
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const list = [_][2]f64{ .{ 1.0, 0 }, .{ 2, 0 }, .{ 3.0, 0.0 }, .{ 4.1, 0 }, .{ 3, 4 }, .{ 5.6, 0 } };
    try w.writeAll("[");
    for (list, 0..) |c, i| {
        if (i > 0) try w.writeAll(", ");
        try w.writeAll(py(isint(c[0], c[1])));
    }
    try w.writeAll("]\n");

    try w.print("{s}\n", .{py(isint(25.000000, 0))});
    try w.print("{s}\n", .{py(isint(24.999999, 0))});
    try w.print("{s}\n", .{py(isint(25.000100, 0))});
    try w.print("{s}\n", .{py(isint(-2.1e120, 0))});
    try w.print("{s}\n", .{py(isint(-5e-2, 0))});
    try w.print("{s}\n", .{py(isint(std.math.nan(f64), 0))});
    try w.print("{s}\n", .{py(isint(std.math.inf(f64), 0))});
    try w.print("{s}\n", .{py(isint(5.0, 0.0))});
    try w.print("{s}\n", .{py(isint(5, -5))});
    try w.flush();
}
