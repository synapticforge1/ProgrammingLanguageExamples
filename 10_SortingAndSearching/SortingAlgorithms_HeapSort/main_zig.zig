// Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn sift_down(a: []i32, start: i32, last: i32) void {
    var root: i32 = start;
    while (((root * 2) + 1) <= last) {
        const child: i32 = (root * 2) + 1;
        var target: i32 = root;
        if (a[@intCast(target)] < a[@intCast(child)]) {
            target = child;
        }
        if (((child + 1) <= last) and (a[@intCast(target)] < a[@intCast(child + 1)])) {
            target = child + 1;
        }
        if (target == root) {
            return;
        }
        {
            const swap_t: i32 = a[@intCast(root)];
            a[@intCast(root)] = a[@intCast(target)];
            a[@intCast(target)] = swap_t;
        }
        root = target;
    }
}

fn heap_sort(a: []i32, n: i32) void {
    var start: i32 = @divTrunc(n - 2, 2);
    while (start >= 0) {
        sift_down(a, start, n - 1);
        start = start - 1;
    }
    var last: i32 = n - 1;
    while (last > 0) {
        {
            const swap_t: i32 = a[@intCast(0)];
            a[@intCast(0)] = a[@intCast(last)];
            a[@intCast(last)] = swap_t;
        }
        last = last - 1;
        sift_down(a, 0, last);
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
    heap_sort(&a, n);
    try show(w, &a);
    try w.flush();
}
