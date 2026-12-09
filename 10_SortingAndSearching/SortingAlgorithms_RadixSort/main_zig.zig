// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Written for this collection from the task description (Rosetta Code has no Zig solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// LSD radix sort (base 10); values are offset by the minimum so negatives work.
fn radixSort(alloc: std.mem.Allocator, a: []i32) !void {
    var mn = a[0];
    var mx = a[0];
    for (a) |x| {
        mn = @min(mn, x);
        mx = @max(mx, x);
    }
    const b = try alloc.alloc(i32, a.len);
    defer alloc.free(b);
    var e: i64 = 1;
    while (@divTrunc(@as(i64, mx) - mn, e) > 0) : (e *= 10) {
        var cnt: [10]usize = @splat(0);
        for (a) |x| cnt[digit(x, mn, e)] += 1;
        for (1..10) |d| cnt[d] += cnt[d - 1];
        var i = a.len;
        while (i > 0) {
            i -= 1;
            const d = digit(a[i], mn, e);
            cnt[d] -= 1;
            b[cnt[d]] = a[i];
        }
        @memcpy(a, b);
    }
}

fn digit(x: i32, mn: i32, e: i64) usize {
    return @intCast(@mod(@divTrunc(@as(i64, x) - mn, e), 10));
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
    try radixSort(init.gpa, &a);
    try show(w, &a);
    try w.flush();
}
