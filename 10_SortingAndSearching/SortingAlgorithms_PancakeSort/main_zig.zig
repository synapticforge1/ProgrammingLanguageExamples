// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn flip(a: []i32, k: i32) void {
    var lo: i32 = 0;
    var hi: i32 = k;
    while (lo < hi) {
        {
            const swap_t: i32 = a[@intCast(lo)];
            a[@intCast(lo)] = a[@intCast(hi)];
            a[@intCast(hi)] = swap_t;
        }
        lo = lo + 1;
        hi = hi - 1;
    }
}

fn pancake_sort(a: []i32, n: i32) void {
    var top: i32 = n;
    while (top > 1) {
        var mx: i32 = 0;
        var i: i32 = 1;
        while (i < top) {
            if (a[@intCast(i)] > a[@intCast(mx)]) {
                mx = i;
            }
            i = i + 1;
        }
        if (mx != (top - 1)) {
            if (mx > 0) {
                flip(a, mx);
            }
            flip(a, top - 1);
        }
        top = top - 1;
    }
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
    pancake_sort(&a, n);
    try show(w, &a);
    try w.flush();
}
