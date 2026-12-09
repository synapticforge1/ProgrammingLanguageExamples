// Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn insertion_sort(a: []i32, n: i32) void {
    var i: i32 = 1;
    while (i < n) {
        const x: i32 = a[@intCast(i)];
        var j: i32 = i - 1;
        while ((j >= 0) and (a[@intCast(j)] > x)) {
            a[@intCast(j + 1)] = a[@intCast(j)];
            j = j - 1;
        }
        a[@intCast(j + 1)] = x;
        i = i + 1;
    }
}

fn show(w: anytype, a: []const i32) !void {
    for (a, 0..) |v, i| try w.print("{s}{d}", .{ if (i == 0) "" else " ", v });
    try w.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var a = [_]i32{ 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    const n: i32 = @intCast(a.len);
    try show(w, &a);
    insertion_sort(&a, n);
    try show(w, &a);
    try w.flush();
}
