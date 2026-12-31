// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Writer = std.Io.Writer;

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
fn aux(a: std.mem.Allocator, n: usize, k: usize) ![][]u8 {
    var r: std.ArrayList([]u8) = .empty;
    if (n == 1) {
        try r.append(a, try std.fmt.allocPrint(a, "{d}", .{k}));
    } else if (n == 2) {
        try r.append(a, try std.fmt.allocPrint(a, "[{d}, {d}]", .{ k, k + 1 }));
    } else {
        for (1..n) |i| {
            const us = try aux(a, i, k);
            const vs = try aux(a, n - i, k + i);
            for (us) |u| {
                for (vs) |v| {
                    try r.append(a, try std.fmt.allocPrint(a, "[{s}, {s}]", .{ u, v }));
                }
            }
        }
    }
    return r.toOwnedSlice(a);
}

fn order(w: *Writer, s: *const [16][16]usize, i: usize, j: usize) !void {
    if (i == j) {
        try w.print("{c}", .{@as(u8, @intCast(i + 65))});
    } else {
        try w.writeAll("(");
        try order(w, s, i, s[i][j]);
        try order(w, s, s[i][j] + 1, j);
        try w.writeAll(")");
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const a = init.arena.allocator();

    for (try aux(a, 4, 0)) |u| try w.print("{s}\n", .{u});
    try w.writeAll("\n");

    const l1 = [_]i64{ 5, 6, 3, 1 };
    const l2 = [_]i64{ 1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2 };
    const l3 = [_]i64{ 1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10 };
    const lists = [_][]const i64{ &l1, &l2, &l3 };
    for (lists) |dims| {
        const n = dims.len - 1;
        var m = std.mem.zeroes([16][16]i64);
        var s = std.mem.zeroes([16][16]usize);
        for (1..n) |len| {
            for (0..n - len) |i| {
                const j = i + len;
                m[i][j] = std.math.maxInt(i32);
                for (i..j) |k| {
                    const cost = m[i][k] + m[k + 1][j] + dims[i] * dims[k + 1] * dims[j + 1];
                    if (cost < m[i][j]) {
                        m[i][j] = cost;
                        s[i][j] = k;
                    }
                }
            }
        }
        try w.writeAll("Dims  : [");
        for (dims, 0..) |d, idx| {
            if (idx > 0) try w.writeAll(", ");
            try w.print("{d}", .{d});
        }
        try w.writeAll("]\nOrder : ");
        try order(w, &s, 0, n - 1);
        try w.print("\nCost  : {d}\n\n", .{m[0][n - 1]});
    }
    try w.flush();
}
