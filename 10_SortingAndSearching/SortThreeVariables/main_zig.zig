// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn sort3(comptime T: type, x: *T, y: *T, z: *T, lt: fn (T, T) bool) void {
    if (lt(y.*, x.*)) std.mem.swap(T, x, y);
    if (lt(z.*, y.*)) std.mem.swap(T, y, z);
    if (lt(y.*, x.*)) std.mem.swap(T, x, y);
}

fn ltStr(a: []const u8, b: []const u8) bool {
    return std.mem.lessThan(u8, a, b);
}

fn ltInt(a: i64, b: i64) bool {
    return a < b;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var sx: []const u8 = "lions, tigers, and";
    var sy: []const u8 = "bears, oh my!";
    var sz: []const u8 = "(from the \"Wizard of OZ\")";
    try w.print("Before: x = {s}; y = {s}; z = {s}\n", .{ sx, sy, sz });
    sort3([]const u8, &sx, &sy, &sz, ltStr);
    try w.print("After:  x = {s}; y = {s}; z = {s}\n", .{ sx, sy, sz });

    var x: i64 = 77444;
    var y: i64 = -12;
    var z: i64 = 0;
    try w.print("Before: x = {d}; y = {d}; z = {d}\n", .{ x, y, z });
    sort3(i64, &x, &y, &z, ltInt);
    try w.print("After:  x = {d}; y = {d}; z = {d}\n", .{ x, y, z });
    try w.flush();
}
