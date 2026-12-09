// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn bubbleSort(a: []i32) void {
    var n = a.len;
    var swapped = true;
    while (swapped) {
        swapped = false;
        var i: usize = 1;
        while (i < n) : (i += 1) {
            if (a[i] < a[i - 1]) {
                std.mem.swap(i32, &a[i], &a[i - 1]);
                swapped = true;
            }
        }
        n -= 1;
    }
}

fn printAll(w: anytype, a: []const i32) !void {
    for (a, 0..) |v, i| try w.print("{s}{d}", .{ if (i == 0) "" else " ", v });
    try w.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var a = [_]i32{ 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    try printAll(w, &a);
    bubbleSort(&a);
    try printAll(w, &a);
    try w.flush();
}
