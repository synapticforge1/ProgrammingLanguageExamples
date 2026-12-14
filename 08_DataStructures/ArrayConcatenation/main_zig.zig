// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data and Zig 0.17 output. See ATTRIBUTION.md.
const std = @import("std");

fn show(w: anytype, v: []const u32) !void {
    try w.print("[", .{});
    for (v, 0..) |x, i| try w.print("{s}{d}", .{ if (i == 0) "" else ", ", x });
    try w.print("]", .{});
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;

    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var array1 = [_]u32{ 1, 2, 3, 4, 5 };
    var array2 = [_]u32{ 6, 6, 6, 6, 6 };

    const slice3 = try std.mem.concat(allocator, u32, &[_][]const u32{ &array1, &array2 });
    defer allocator.free(slice3);

    try show(w, &array1);
    try w.print(" ~ ", .{});
    try show(w, &array2);
    try w.print(" => ", .{});
    try show(w, slice3);
    try w.print("\n", .{});
    try w.flush();
}
