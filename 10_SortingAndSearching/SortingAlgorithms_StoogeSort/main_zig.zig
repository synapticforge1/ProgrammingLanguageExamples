// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn stoogeSortRange(a: []i32, i: usize, j: usize) void {
    if (a[j] < a[i]) std.mem.swap(i32, &a[i], &a[j]);
    if (j - i > 1) {
        const t = (j - i + 1) / 3;
        stoogeSortRange(a, i, j - t);
        stoogeSortRange(a, i + t, j);
        stoogeSortRange(a, i, j - t);
    }
}

fn stoogeSort(a: []i32) void {
    stoogeSortRange(a, 0, a.len - 1);
}

fn show(w: *std.Io.Writer, a: []const i32) !void {
    for (a, 0..) |v, i| try w.print("{s}{d}", .{ if (i == 0) "" else " ", v });
    try w.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var a = [_]i32{ 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    try show(w, &a);
    stoogeSort(&a);
    try show(w, &a);
    try w.flush();
}
