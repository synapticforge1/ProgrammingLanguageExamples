// Rosetta Code: String concatenation - https://rosettacode.org/wiki/String_concatenation
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (the page's version is a test using std.debug.warn, std.mem.concat and std.mem.join). See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const hello = "hello";

    // Method 1: array concatenation (values known at compile time)
    const at_comptime = hello ++ " world";
    try w.print("{s}\n", .{at_comptime});

    // Method 2: std.mem.concat
    const concatenated = try std.mem.concat(init.gpa, u8, &[_][]const u8{ hello, " world" });
    defer init.gpa.free(concatenated);
    try w.print("{s}\n", .{concatenated});

    try w.flush();
}
