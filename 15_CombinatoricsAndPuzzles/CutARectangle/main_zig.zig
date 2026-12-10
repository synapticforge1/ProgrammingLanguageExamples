// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

var grid: [11 * 11]u8 = undefined;
var w: i32 = 0;
var h: i32 = 0;
var len: i32 = 0;
var cnt: u64 = 0;
var next: [4]i32 = undefined;
const dir = [4][2]i32{ .{ 0, -1 }, .{ -1, 0 }, .{ 0, 1 }, .{ 1, 0 } };

fn walk(y: i32, x: i32) void {
    if (y == 0 or y == h or x == 0 or x == w) {
        cnt += 2;
        return;
    }

    const t: i32 = y * (w + 1) + x;
    grid[@intCast(t)] += 1;
    grid[@intCast(len - t)] += 1;

    for (0..4) |i| {
        if (grid[@intCast(t + next[i])] == 0)
            walk(y + dir[i][0], x + dir[i][1]);
    }

    grid[@intCast(t)] -= 1;
    grid[@intCast(len - t)] -= 1;
}

fn solve(hh: i32, ww: i32, recur: bool) u64 {
    h = hh;
    w = ww;

    if (h & 1 != 0) std.mem.swap(i32, &h, &w);
    if (h & 1 != 0) return 0;
    if (w == 1) return 1;
    if (w == 2) return @intCast(h);
    if (h == 2) return @intCast(w);

    const cy = @divTrunc(h, 2);
    const cx = @divTrunc(w, 2);

    len = (h + 1) * (w + 1);
    @memset(grid[0..@intCast(len)], 0);
    len -= 1;

    next[0] = -1;
    next[1] = -w - 1;
    next[2] = 1;
    next[3] = w + 1;

    if (recur) cnt = 0;
    var x = cx + 1;
    while (x < w) : (x += 1) {
        const t = cy * (w + 1) + x;
        grid[@intCast(t)] = 1;
        grid[@intCast(len - t)] = 1;
        walk(cy - 1, x);
    }
    cnt += 1;

    if (h == w) {
        cnt *= 2;
    } else if (w & 1 == 0 and recur) {
        _ = solve(w, h, false);
    }

    return cnt;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const out = &fw.interface;

    var y: i32 = 1;
    while (y <= 9) : (y += 1) {
        var x: i32 = 1;
        while (x <= y) : (x += 1) {
            if (x & 1 == 0 or y & 1 == 0)
                try out.print("{d} x {d}: {d}\n", .{ y, x, solve(y, x, true) });
        }
    }
    try out.flush();
}
