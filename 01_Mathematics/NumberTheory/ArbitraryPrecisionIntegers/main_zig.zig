// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (the allocator, stdout writer and the shared output line of main_py.py). See ATTRIBUTION.md.
const std = @import("std");
const bigint = std.math.big.int.Managed;

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    var a = try bigint.initSet(gpa, 5);
    defer a.deinit();
    try a.pow(&a, try std.math.powi(u32, 4, try std.math.powi(u32, 3, 2)));

    const s = try a.toString(gpa, 10, .lower);
    defer gpa.free(s);

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("5**4**3**2 = {s}...{s} and has {d} digits\n", .{ s[0..20], s[s.len - 20 ..], s.len });
    try w.flush();
}
