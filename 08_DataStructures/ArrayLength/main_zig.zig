// Rosetta Code: Array length - https://rosettacode.org/wiki/Array_length
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer). See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    // left hand side type can be ommitted
    const array: [4][]const u8 = [_][]const u8{ "foo", "bar", "baz", "biff" };
    // slices and arrays have an len field
    try w.print("the array has {d} elements\n", .{array.len});
    try w.flush();
}
