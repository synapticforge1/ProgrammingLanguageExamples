// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn squaredSum(l: []const i32) i32 {
    var sum: i32 = 0;
    for (l) |x| sum += x * x;
    return sum;
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const list = [_]i32{ 1, 2, 3, 4, 5 };
    try w.print("{d}\n", .{squaredSum(&list)});
    try w.print("{d}\n", .{squaredSum(&list)});
    try w.print("{d}\n", .{squaredSum(&list)});
    try w.print("{d}\n", .{squaredSum(&[_]i32{})});
    try w.flush();
}
