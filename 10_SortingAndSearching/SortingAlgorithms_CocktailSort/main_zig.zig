// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn sortArray(a: []i32) void {
    var lo: usize = 0;
    var hi: usize = a.len - 1;
    var swapped = true;
    while (swapped) {
        swapped = false;
        var i: usize = lo;
        while (i < hi) : (i += 1) {
            if (a[i] > a[i + 1]) {
                std.mem.swap(i32, &a[i], &a[i + 1]);
                swapped = true;
            }
        }
        if (!swapped) break;
        swapped = false;
        hi -= 1;
        i = hi;
        while (i > lo) {
            i -= 1;
            if (a[i] > a[i + 1]) {
                std.mem.swap(i32, &a[i], &a[i + 1]);
                swapped = true;
            }
        }
        lo += 1;
    }
}

fn show(w: *std.Io.Writer, a: []const i32) !void {
    for (a, 0..) |v, i| {
        if (i > 0) try w.writeAll(" ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var a = [_]i32{ 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    try show(w, &a);
    sortArray(&a);
    try show(w, &a);
    try w.flush();
}
