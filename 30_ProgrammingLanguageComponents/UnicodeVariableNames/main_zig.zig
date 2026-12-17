// Rosetta Code: Unicode variable names - https://rosettacode.org/wiki/Unicode_variable_names
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 stdout (std.debug.print writes to stderr). See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [64]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var @"Δ": i32 = 1;
    @"Δ" += 1;
    try w.print("{d}\n", .{@"Δ"});
    try w.flush();
}
