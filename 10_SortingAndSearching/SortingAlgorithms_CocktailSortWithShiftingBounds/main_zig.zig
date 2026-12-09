// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn sortArray(a: []i32) void {
    var b: i64 = 0;
    var e: i64 = @as(i64, @intCast(a.len)) - 1;
    while (b <= e) {
        var nb = e;
        var ne = b;
        var i: i64 = b;
        while (i < e) : (i += 1) {
            const u: usize = @intCast(i);
            if (a[u] > a[u + 1]) {
                std.mem.swap(i32, &a[u], &a[u + 1]);
                ne = i;
            }
        }
        e = ne;
        i = e - 1;
        while (i >= b) : (i -= 1) {
            const u: usize = @intCast(i);
            if (a[u] > a[u + 1]) {
                std.mem.swap(i32, &a[u], &a[u + 1]);
                nb = i;
            }
        }
        b = nb + 1;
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
    var a = [_]i32{ 7, 6, 5, 9, 8, 4, 3, 1, 2, 0 };
    try show(w, &a);
    sortArray(&a);
    try show(w, &a);
    try w.flush();
}
