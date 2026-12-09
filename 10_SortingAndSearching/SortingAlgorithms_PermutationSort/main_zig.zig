// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn in_order(a: []const i32, n: i32) bool {
    var i: i32 = 1;
    while (i < n) {
        if (a[@intCast(i - 1)] > a[@intCast(i)]) {
            return false;
        }
        i = i + 1;
    }
    return true;
}

fn next_permutation(a: []i32, n: i32) void {
    var i: i32 = n - 2;
    while ((i >= 0) and (a[@intCast(i)] >= a[@intCast(i + 1)])) {
        i = i - 1;
    }
    if (i < 0) {
        var lo: i32 = 0;
        var hi: i32 = n - 1;
        while (lo < hi) {
            {
                const swap_t: i32 = a[@intCast(lo)];
                a[@intCast(lo)] = a[@intCast(hi)];
                a[@intCast(hi)] = swap_t;
            }
            lo = lo + 1;
            hi = hi - 1;
        }
        return;
    }
    var j: i32 = n - 1;
    while (a[@intCast(j)] <= a[@intCast(i)]) {
        j = j - 1;
    }
    {
        const swap_t: i32 = a[@intCast(i)];
        a[@intCast(i)] = a[@intCast(j)];
        a[@intCast(j)] = swap_t;
    }
    var lo2: i32 = i + 1;
    var hi2: i32 = n - 1;
    while (lo2 < hi2) {
        {
            const swap_t: i32 = a[@intCast(lo2)];
            a[@intCast(lo2)] = a[@intCast(hi2)];
            a[@intCast(hi2)] = swap_t;
        }
        lo2 = lo2 + 1;
        hi2 = hi2 - 1;
    }
}

fn permutation_sort(a: []i32, n: i32) void {
    while (!in_order(a, n)) {
        next_permutation(a, n);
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
    var a = [_]i32{ 4, 65, 2, -31, 0, 99, 2, 83 };
    const n: i32 = @intCast(a.len);
    try show(w, &a);
    permutation_sort(&a, n);
    try show(w, &a);
    try w.flush();
}
