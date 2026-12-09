// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.process.Init main and the std.Io stdout writer). See ATTRIBUTION.md.
const std = @import("std");
const assert = std.debug.assert;

pub fn main(init: std.process.Init) !void {
    const n: i64 = 42;
    assert(n == 42); // On failure, an `unreachable` is reached

    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("Assertion passed: the value is {d}\n", .{n});
    try w.flush();
}
