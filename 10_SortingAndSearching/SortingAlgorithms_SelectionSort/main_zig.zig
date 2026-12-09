// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn selectionSort(a: []i32) void {
    var i: usize = 0;
    while (i + 1 < a.len) : (i += 1) {
        var m = i;
        var j = i + 1;
        while (j < a.len) : (j += 1) {
            if (a[j] < a[m]) m = j;
        }
        std.mem.swap(i32, &a[i], &a[m]);
    }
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
    selectionSort(&a);
    try show(w, &a);
    try w.flush();
}
