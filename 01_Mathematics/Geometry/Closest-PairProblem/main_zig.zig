// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y). The cell lists of the
// last step are chains through a `next` array (cells map to the first index), in ascending index order.
const std = @import("std");

const XY = struct { x: f64, y: f64, key: i64 };

fn distance(p1: XY, p2: XY) f64 {
    const dx = p2.x - p1.x;
    const dy = p2.y - p1.y;
    return @sqrt(dx * dx + dy * dy);
}

fn cellKey(p: XY, inv_b: f64, mx: i64) i64 {
    return @as(i64, @intFromFloat(p.x * inv_b)) * mx + @as(i64, @intFromFloat(p.y * inv_b));
}

fn closestPair(gpa: std.mem.Allocator, input: []const XY) !?[2]XY {
    if (input.len < 2) return error.TwoPointsRequired;
    var s = try gpa.dupe(XY, input);
    const scale: f64 = 100.0;
    var dxi: f64 = 0.0;
    var j: usize = 1;
    while (true) : (j += 1) {
        const rp = j % s.len;
        const xi = s[rp];
        dxi = 2 * scale;
        for (s, 0..) |q, p| {
            if (p != rp) {
                const dq = distance(xi, q);
                if (dq < dxi) dxi = dq;
            }
        }
        const inv_b = 3 / dxi;
        const mx: i64 = @as(i64, @intFromFloat(scale * inv_b)) + 1;
        var hm: std.AutoHashMapUnmanaged(i64, u32) = .empty;
        for (s) |*p| {
            const key = cellKey(p.*, inv_b, mx);
            p.key = key;
            const gop = try hm.getOrPut(gpa, key);
            if (!gop.found_existing) gop.value_ptr.* = 0;
            gop.value_ptr.* += 1;
        }
        var s2: std.ArrayList(XY) = .empty;
        const nx = [9]i64{ -mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1 };
        for (s) |p| {
            var nn: u32 = 0;
            for (nx) |ofs| {
                nn += hm.get(p.key + ofs) orelse 0;
                if (nn > 1) {
                    try s2.append(gpa, p);
                    break;
                }
            }
        }
        hm.deinit(gpa);
        if (s2.items.len == 0) break;
        gpa.free(s);
        s = try s2.toOwnedSlice(gpa);
    }
    const inv_b2 = 1 / dxi;
    const mx2: i64 = @as(i64, @intFromFloat(scale * inv_b2)) + 1;
    var hm2: std.AutoHashMapUnmanaged(i64, u32) = .empty;
    const next = try gpa.alloc(i64, s.len);
    var i: usize = s.len;
    while (i > 0) {
        i -= 1;
        const key = cellKey(s[i], inv_b2, mx2);
        s[i].key = key;
        const gop = try hm2.getOrPut(gpa, key);
        next[i] = if (gop.found_existing) @as(i64, gop.value_ptr.*) else -1;
        gop.value_ptr.* = @intCast(i);
    }
    var min: f64 = scale * 2;
    var best: ?[2]XY = null;
    const nx2 = [9]i64{ -mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1 };
    for (s, 0..) |p, ip| {
        for (nx2) |ofs| {
            var iq: i64 = if (hm2.get(p.key + ofs)) |h| @as(i64, h) else -1;
            while (iq >= 0) : (iq = next[@intCast(iq)]) {
                const q = s[@intCast(iq)];
                if (ip != @as(usize, @intCast(iq))) {
                    const d1 = distance(p, q);
                    if (d1 < min) {
                        min = d1;
                        best = .{ p, q };
                    }
                }
            }
        }
    }
    return best;
}

var state: i64 = 1;

fn coord() f64 {
    state = @mod(state * 48271, 2147483647);
    return @as(f64, @floatFromInt(@mod(state, 100000000))) / 1e6;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.arena.allocator();
    const n = 20000;
    const points = try gpa.alloc(XY, n);
    for (points) |*p| {
        const x = coord();
        const y = coord();
        p.* = .{ .x = x, .y = y, .key = 0 };
    }
    if (try closestPair(gpa, points)) |r| {
        try w.print("Point 1: {{X: {d:.6}, Y: {d:.6}}}\n", .{ r[0].x, r[0].y });
        try w.print("Point 2: {{X: {d:.6}, Y: {d:.6}}}\n", .{ r[1].x, r[1].y });
        try w.print("Distance: {d:.10}\n", .{distance(r[0], r[1])});
    }
    try w.flush();
}
