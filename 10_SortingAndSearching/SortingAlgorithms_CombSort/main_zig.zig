// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn sortArray(a: []i32) void {
    const n = a.len;
    var gap: usize = n;
    var swapped = true;
    while (gap > 1 or swapped) {
        gap = gap * 10 / 13;
        if (gap == 9 or gap == 10) gap = 11;
        if (gap < 1) gap = 1;
        swapped = false;
        var i: usize = 0;
        while (i + gap < n) : (i += 1) {
            const j = i + gap;
            if (a[i] > a[j]) {
                std.mem.swap(i32, &a[i], &a[j]);
                swapped = true;
            }
        }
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
