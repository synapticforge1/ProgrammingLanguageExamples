// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Transliterated from main_kt.kt (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn nextPerm(perm: []u8) bool {
    const size = perm.len;
    if (size < 2) return false;
    var k: isize = -1;
    var i: isize = @as(isize, @intCast(size)) - 2;
    while (i >= 0) : (i -= 1) {
        const u: usize = @intCast(i);
        if (perm[u] < perm[u + 1]) {
            k = i;
            break;
        }
    }
    if (k == -1) return false; // last permutation
    const ku: usize = @intCast(k);
    var l: usize = size - 1;
    while (l >= ku) : (l -= 1) {
        if (perm[ku] < perm[l]) {
            std.mem.swap(u8, &perm[ku], &perm[l]);
            std.mem.reverse(u8, perm[ku + 1 ..]);
            break;
        }
    }
    return true;
}

fn isMonotonic(list: []const u8) bool {
    var i: usize = 1;
    while (i < list.len) : (i += 1) {
        if (list[i] < list[i - 1]) return false;
    }
    return true;
}

fn partitions(w: anytype, sizes: []const usize) !void {
    try w.print("\npartitions([", .{});
    for (sizes, 0..) |s, i| try w.print("{s}{d}", .{ if (i == 0) "" else ", ", s });
    try w.print("]) -> \n\n", .{});

    var total: usize = 0;
    for (sizes) |s| total += s;
    var perm: [16]u8 = undefined;
    for (0..total) |i| perm[i] = @intCast(i + 1);
    const p = perm[0..total];

    while (true) {
        var valid = true;
        var sum: usize = 0;
        for (sizes) |size| {
            if (!isMonotonic(p[sum .. sum + size])) {
                valid = false;
                break;
            }
            sum += size;
        }
        if (valid) {
            try w.print("    [", .{});
            sum = 0;
            for (sizes, 0..) |size, bi| {
                try w.print("{s}[", .{if (bi == 0) "" else ", "});
                for (p[sum .. sum + size], 0..) |v, j| try w.print("{s}{d}", .{ if (j == 0) "" else ", ", v });
                try w.print("]", .{});
                sum += size;
            }
            try w.print("]\n", .{});
        }
        if (!nextPerm(p)) break;
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("Tests of the partitions function:\n", .{});
    try partitions(w, &.{ 2, 0, 2 });
    try partitions(w, &.{ 1, 1, 1 });
    try w.flush();
}
