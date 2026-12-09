// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn merge_sort_rec(a: []i32, b: []i32, lo: i32, hi: i32) void {
    if ((hi - lo) < 2) {
        return;
    }
    const mid: i32 = @divTrunc(lo + hi, 2);
    merge_sort_rec(a, b, lo, mid);
    merge_sort_rec(a, b, mid, hi);
    var i: i32 = lo;
    var j: i32 = mid;
    var k: i32 = lo;
    while (k < hi) {
        if ((i < mid) and ((j >= hi) or (a[@intCast(i)] <= a[@intCast(j)]))) {
            b[@intCast(k)] = a[@intCast(i)];
            i = i + 1;
        } else {
            b[@intCast(k)] = a[@intCast(j)];
            j = j + 1;
        }
        k = k + 1;
    }
    k = lo;
    while (k < hi) {
        a[@intCast(k)] = b[@intCast(k)];
        k = k + 1;
    }
}

fn merge_sort(a: []i32, n: i32) void {
    var b = std.mem.zeroes([256]i32);
    merge_sort_rec(a, &b, 0, n);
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
    merge_sort(&a, n);
    try show(w, &a);
    try w.flush();
}
