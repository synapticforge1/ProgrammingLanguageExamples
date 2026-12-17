// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const std = @import("std");

pub const MyClass = struct {
    const Self = @This();

    pub fn instanceMethod(self: Self, w: *std.Io.Writer, s: []const u8) !void {
        _ = self;
        try w.print("{s}\n", .{s});
    }

    // no self parameter: a static method
    pub fn staticMethod(w: *std.Io.Writer, s: []const u8) !void {
        try w.print("{s}\n", .{s});
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const mc = MyClass{};
    try mc.instanceMethod(w, "Hello instance world!");
    try MyClass.staticMethod(w, "Hello static world!");
    try w.flush();
}
