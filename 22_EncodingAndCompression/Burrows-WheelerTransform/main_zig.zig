// Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const STX: u8 = 2;
const ETX: u8 = 3;
const MAXN = 64;
const Row = [MAXN]u8;
const Ctx = struct { n: usize };

fn lessThan(ctx: Ctx, a: Row, b: Row) bool {
    return std.mem.order(u8, a[0..ctx.n], b[0..ctx.n]) == .lt;
}

// Writes the transform of s into r and returns its length, or error.HasMarker.
fn bwt(s: []const u8, r: []u8) !usize {
    if (std.mem.indexOfScalar(u8, s, STX) != null or std.mem.indexOfScalar(u8, s, ETX) != null) return error.HasMarker;
    const len = s.len + 2;
    var ss: Row = undefined;
    ss[0] = STX;
    @memcpy(ss[1 .. len - 1], s);
    ss[len - 1] = ETX;
    var table: [MAXN]Row = undefined;
    for (0..len) |i| {
        for (0..len) |j| table[i][j] = ss[(i + j) % len];
    }
    std.mem.sort(Row, table[0..len], Ctx{ .n = len }, lessThan);
    for (0..len) |i| r[i] = table[i][len - 1];
    return len;
}

fn ibwt(r: []const u8, s: []u8) usize {
    const len = r.len;
    var table: [MAXN]Row = undefined;
    for (0..len) |i| @memset(&table[i], 0);
    for (0..len) |_| {
        for (0..len) |j| {
            var k = len - 1;
            while (k > 0) : (k -= 1) table[j][k] = table[j][k - 1];
            table[j][0] = r[j];
        }
        std.mem.sort(Row, table[0..len], Ctx{ .n = len }, lessThan);
    }
    for (0..len) |i| {
        if (table[i][len - 1] == ETX) {
            @memcpy(s[0 .. len - 2], table[i][1 .. len - 1]);
            return len - 2;
        }
    }
    return 0;
}

fn makePrintable(s: []const u8, t: []u8) []u8 {
    for (s, 0..) |c, i| t[i] = if (c == STX) '^' else if (c == ETX) '|' else c;
    return t[0..s.len];
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const tests = [_][]const u8{
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\x02ABC\x03",
    };
    for (tests) |test_str| {
        var tbuf: [MAXN]u8 = undefined;
        try w.print("{s}\n --> ", .{makePrintable(test_str, &tbuf)});
        var r: [MAXN]u8 = undefined;
        const rl = bwt(test_str, &r) catch {
            try w.print("String can't contain STX or ETX\n", .{});
            continue;
        };
        try w.print("{s}\n", .{makePrintable(r[0..rl], &tbuf)});
        var s: [MAXN]u8 = undefined;
        const sl = ibwt(r[0..rl], &s);
        try w.print(" --> {s}\n\n", .{makePrintable(s[0..sl], &tbuf)});
    }
    try w.flush();
}
