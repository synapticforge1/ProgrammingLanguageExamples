// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Case = struct { []const u8, []const u8 };

fn toks(s: []const u8, out: *[16][]const u8) usize {
    var n: usize = 0;
    if (std.mem.indexOfScalar(u8, s, ' ') != null) {
        var it = std.mem.tokenizeScalar(u8, s, ' ');
        while (it.next()) |w| : (n += 1) out[n] = w;
    } else {
        for (0..s.len) |i| {
            out[i] = s[i .. i + 1];
            n += 1;
        }
    }
    return n;
}

fn joined(w: anytype, l: []const []const u8) !void {
    for (l, 0..) |t, i| {
        if (i > 0) try w.writeAll(" ");
        try w.writeAll(t);
    }
}

fn joinedLen(l: []const []const u8) usize {
    var n: usize = 0;
    for (l, 0..) |t, i| n += t.len + (if (i > 0) @as(usize, 1) else 0);
    return n;
}

fn orderDisjoint(data: [][]const u8, items: []const []const u8) void {
    var used: [16]bool = @splat(false);
    var idx: [16]usize = undefined;
    var k: usize = 0;
    for (items) |it| {
        for (data, 0..) |d, j| {
            if (!used[j] and std.mem.eql(u8, d, it)) {
                used[j] = true;
                idx[k] = j;
                k += 1;
                break;
            }
        }
    }
    std.mem.sort(usize, idx[0..k], {}, std.sort.asc(usize));
    for (idx[0..k], 0..) |j, i| data[j] = items[i];
}

fn pad(w: anytype, used: usize, width: usize) !void {
    var i = used;
    while (i < width) : (i += 1) try w.writeAll(" ");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const cases = [_]Case{
        .{ "the cat sat on the mat", "mat cat" }, .{ "the cat sat on the mat", "cat mat" },
        .{ "ABCABCABC", "CACA" },                 .{ "ABCABDABE", "EADA" },
        .{ "AB", "B" },                           .{ "AB", "BA" },
        .{ "ABBA", "BA" },                        .{ "", "" },
        .{ "A", "A" },                            .{ "AB", "" },
        .{ "ABBA", "AB" },                        .{ "ABAB", "AB" },
        .{ "ABAB", "BABA" },                      .{ "ABCCBA", "ACAC" },
        .{ "ABCCBA", "CACA" },
    };
    for (cases) |c| {
        var dbuf: [16][]const u8 = undefined;
        var ibuf: [16][]const u8 = undefined;
        const dn = toks(c[0], &dbuf);
        const in = toks(c[1], &ibuf);
        const d = dbuf[0..dn];
        const it = ibuf[0..in];
        try w.writeAll("Data M: '");
        try joined(w, d);
        try w.writeAll("'");
        try pad(w, joinedLen(d) + 2, 24);
        try w.writeAll(" Order N: '");
        try joined(w, it);
        try w.writeAll("'");
        try pad(w, joinedLen(it) + 2, 9);
        orderDisjoint(d, it);
        try w.writeAll(" -> M' '");
        try joined(w, d);
        try w.writeAll("'\n");
    }
    try w.flush();
}
