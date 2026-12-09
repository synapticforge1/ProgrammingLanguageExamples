// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn show(w: *std.Io.Writer, nums: []const i32) !void {
    for (nums, 0..) |n, i| {
        if (i > 0) try w.print(" ", .{});
        try w.print("{d}", .{n});
    }
    try w.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var nums = [_]i32{ 2, 4, 3, 1, 2 };
    try show(w, &nums);
    std.mem.sort(i32, &nums, {}, std.sort.asc(i32));
    try show(w, &nums);
    try w.flush();
}
