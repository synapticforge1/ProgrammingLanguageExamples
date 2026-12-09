// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn shellSort(a: []i32) void {
    var h = a.len / 2;
    while (h > 0) : (h /= 2) {
        var i = h;
        while (i < a.len) : (i += 1) {
            const t = a[i];
            var j = i;
            while (j >= h and a[j - h] > t) : (j -= h) a[j] = a[j - h];
            a[j] = t;
        }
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
    shellSort(&a);
    try show(w, &a);
    try w.flush();
}
