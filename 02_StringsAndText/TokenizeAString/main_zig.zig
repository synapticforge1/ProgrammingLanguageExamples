// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer). See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const string = "Hello,How,Are,You,Today";
    var tokens = std.mem.splitScalar(u8, string, ',');
    try w.print("{s}", .{tokens.next().?});
    while (tokens.next()) |token| {
        try w.print(".{s}", .{token});
    }
    try w.print("\n", .{});
    try w.flush();
}
