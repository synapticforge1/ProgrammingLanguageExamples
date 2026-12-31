// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (stdout through std.Io.File.Writer). See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const a = @Vector(3, i32){ 1, 3, -5 };
    const b = @Vector(3, i32){ 4, -2, -1 };
    const dot: i32 = @reduce(.Add, a * b);

    try w.print("{d}\n", .{dot});
    try w.flush();
}
