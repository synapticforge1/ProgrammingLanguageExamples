// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const std = @import("std");

const math = std.math;

fn show(w: *std.Io.Writer, x: f64) !void {
    try w.print("{}\n", .{math.isInf(x)});
    try w.print("{}\n", .{math.isFinite(x)});
    try w.print("{} {}\n", .{ x < 0, x > 0 });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const infinite_value: f64 = comptime std.math.inf(f64);
    try show(w, infinite_value);
    try show(w, -infinite_value);
    try w.flush();
}
