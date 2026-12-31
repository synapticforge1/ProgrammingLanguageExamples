// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Edge = [2]i32;

const Perimeter = struct {
    v: [16]i32 = undefined,
    n: usize = 0,
    ok: bool = true,
};

fn contains(a: []const i32, x: i32) bool {
    for (a) |y| {
        if (y == x) return true;
    }
    return false;
}

fn rotationEqual(a: []const i32, b: []const i32) bool {
    const n = a.len;
    var r: usize = 0;
    while (r < n) : (r += 1) {
        var ok = true;
        var i: usize = 0;
        while (i < n) : (i += 1) {
            if (a[(r + i) % n] != b[i]) {
                ok = false;
                break;
            }
        }
        if (ok) return true;
    }
    return false;
}

// Checks if two perimeters are equal by rotation or reflection.
fn perimEqual(p1: []const i32, p2: []const i32) bool {
    if (p1.len != p2.len) return false;
    for (p1) |x| {
        if (!contains(p2, x)) return false;
    }
    for (p2) |x| {
        if (!contains(p1, x)) return false;
    }
    if (rotationEqual(p1, p2)) return true;
    var rev: [16]i32 = undefined;
    for (p2, 0..) |x, i| rev[p2.len - 1 - i] = x;
    return rotationEqual(p1, rev[0..p2.len]);
}

fn lessEdge(a: Edge, b: Edge) bool {
    return if (a[0] != b[0]) a[0] < b[0] else a[1] < b[1];
}

fn sortEdges(edges: []Edge) void {
    var i: usize = 1;
    while (i < edges.len) : (i += 1) {
        const x = edges[i];
        var j = i;
        while (j > 0 and lessEdge(x, edges[j - 1])) : (j -= 1) edges[j] = edges[j - 1];
        edges[j] = x;
    }
}

// Converts a collection of edges into an ordered perimeter sequence; ok is false for an invalid edge format.
fn edgeToPeriphery(src: []const Edge) Perimeter {
    var res = Perimeter{};
    var buf: [16]Edge = undefined;
    const total = src.len;
    for (src, 0..) |e, i| buf[i] = e;
    sortEdges(buf[0..total]);
    if (total == 0) return res;
    res.v[0] = buf[0][0];
    res.v[1] = buf[0][1];
    res.n = 2;
    var last = buf[0][1];
    var left = total - 1;
    const rest = buf[1..];
    while (left > 0) {
        var found = false;
        var n: usize = 0;
        while (n < left) : (n += 1) {
            const i = rest[n][0];
            const j = rest[n][1];
            var next: i32 = undefined;
            if (i == last) {
                next = j;
            } else if (j == last) {
                next = i;
            } else continue;
            res.v[res.n] = next;
            res.n += 1;
            last = next;
            var k = n;
            while (k + 1 < left) : (k += 1) rest[k] = rest[k + 1];
            left -= 1;
            found = true;
            break;
        }
        if (!found) {
            res.ok = false;
            return res;
        }
    }
    res.n -= 1;
    return res;
}

pub fn main(init: std.process.Init) !void {
    var obuf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &obuf);
    const w = &fw.interface;

    try w.print("Perimeter format equality checks:\n", .{});
    const q = [_]i32{ 8, 1, 3 };
    const r = [_]i32{ 1, 3, 8 };
    const u = [_]i32{ 18, 8, 14, 10, 12, 17, 19 };
    const v = [_]i32{ 8, 14, 10, 12, 17, 19, 18 };
    try w.print("  Q {s} R\n", .{if (perimEqual(&q, &r)) "==" else "!="});
    try w.print("  U {s} V\n", .{if (perimEqual(&u, &v)) "==" else "!="});

    try w.print("\nEdge to perimeter format translations:\n", .{});
    const e = [_]Edge{ .{ 1, 11 }, .{ 7, 11 }, .{ 1, 7 } };
    const f = [_]Edge{ .{ 11, 23 }, .{ 1, 17 }, .{ 17, 23 }, .{ 1, 11 } };
    const g = [_]Edge{ .{ 8, 14 }, .{ 17, 19 }, .{ 10, 12 }, .{ 10, 14 }, .{ 12, 17 }, .{ 8, 18 }, .{ 18, 19 } };
    const h = [_]Edge{ .{ 1, 3 }, .{ 9, 11 }, .{ 3, 11 }, .{ 1, 11 } };
    const faces = [_][]const Edge{ &e, &f, &g, &h };
    const names = "EFGH";
    for (faces, 0..) |face, k| {
        var shown: [16]Edge = undefined;
        for (face, 0..) |x, i| shown[i] = x;
        sortEdges(shown[0..face.len]);
        try w.print("  {c}: {{", .{names[k]});
        for (shown[0..face.len], 0..) |x, i| {
            if (i > 0) try w.print(", ", .{});
            try w.print("({d}, {d})", .{ x[0], x[1] });
        }
        try w.print("}}\n     -> ", .{});
        const p = edgeToPeriphery(face);
        if (!p.ok) {
            try w.print(">>>Error! Invalid edge format<<<\n", .{});
        } else {
            try w.print("[", .{});
            for (p.v[0..p.n], 0..) |x, i| {
                if (i > 0) try w.print(", ", .{});
                try w.print("{d}", .{x});
            }
            try w.print("]\n", .{});
        }
    }
    try w.flush();
}
