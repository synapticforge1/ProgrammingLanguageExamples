// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Circle sort on the half-open range [lo, hi); returns the number of swaps.
fn circleSortInner(a: []i32, lo: usize, hi: usize) usize {
    const n = hi - lo;
    if (n < 2) return 0;
    var swaps: usize = 0;
    const m = n / 2;
    for (0..m) |i| {
        if (a[hi - (i + 1)] < a[lo + i]) {
            std.mem.swap(i32, &a[hi - (i + 1)], &a[lo + i]);
            swaps += 1;
        }
    }
    if (n & 1 == 1 and a[lo + m] < a[lo + m - 1]) {
        std.mem.swap(i32, &a[lo + m], &a[lo + m - 1]);
        swaps += 1;
    }
    return swaps + circleSortInner(a, lo, lo + m) + circleSortInner(a, lo + m, hi);
}

fn sortArray(a: []i32) void {
    while (circleSortInner(a, 0, a.len) != 0) {}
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
    var a = [_]i32{ 5, -1, 101, -4, 0, 1, 8, 6, 2, 3 };
    try show(w, &a);
    sortArray(&a);
    try show(w, &a);
    try w.flush();
}
