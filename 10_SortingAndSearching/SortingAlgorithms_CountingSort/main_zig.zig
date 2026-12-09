// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Counting sort; the count table is a fixed buffer, so max - min must be < 1024.
fn sortArray(a: []i32) void {
    var lo: i32 = a[0];
    var hi: i32 = a[0];
    for (a) |v| {
        if (v < lo) lo = v;
        if (v > hi) hi = v;
    }
    var count: [1024]u32 = @splat(0);
    for (a) |v| count[@intCast(v - lo)] += 1;
    var z: usize = 0;
    var v: i32 = lo;
    while (v <= hi) : (v += 1) {
        var j: u32 = 0;
        while (j < count[@intCast(v - lo)]) : (j += 1) {
            a[z] = v;
            z += 1;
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
