// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
const std = @import("std");

const MAXP = 128;
const MAXF = 128;
const MAXE = 256;

const Mesh = struct {
    p: [MAXP][3]f64 = undefined,
    f: [MAXF][4]usize = undefined,
    np: usize = 0,
    nf: usize = 0,
};

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
fn r14(x: f64) f64 {
    const neg = x < 0;
    const a = @abs(x);
    var s: f64 = 1.0;
    while (a * s < 1.0e13) s *= 10.0;
    while (a * s >= 1.0e14) s /= 10.0;
    const v = a * s;
    var n = @floor(v);
    const d = v - n;
    if (d > 0.5 or (d == 0.5 and @mod(n, 2.0) == 1.0)) n += 1.0;
    const out = n / s;
    return if (neg) -out else out;
}

// the shortest form of the rounded value, with ".0" on a whole number (Python's repr); zero prints as 0.0
fn fmt(x: f64, buf: []u8) []const u8 {
    if (x == 0) return "0.0";
    const s = std.fmt.bufPrint(buf, "{d}", .{r14(x)}) catch unreachable;
    if (std.mem.indexOfScalar(u8, s, '.') == null) {
        buf[s.len] = '.';
        buf[s.len + 1] = '0';
        return buf[0 .. s.len + 2];
    }
    return s;
}

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
fn subdivide(m: *const Mesh, o: *Mesh) void {
    const np = m.np;
    const nf = m.nf;
    var fp: [MAXF][3]f64 = undefined;
    var keys: [4 * MAXF]u32 = undefined;
    var elo: [MAXE]usize = undefined;
    var ehi: [MAXE]usize = undefined;
    var ef1: [MAXE]usize = undefined;
    var ef2: [MAXE]usize = undefined;
    var ec: [MAXE][3]f64 = undefined;
    var ep: [MAXE][3]f64 = undefined;
    var tf = std.mem.zeroes([MAXP][3]f64);
    var te = std.mem.zeroes([MAXP][3]f64);
    var cf = std.mem.zeroes([MAXP]usize);
    var ce = std.mem.zeroes([MAXP]usize);
    var nk: usize = 0;
    var ne: usize = 0;

    // face point: average of the face's points
    for (0..nf) |f| {
        for (0..3) |j| {
            var s: f64 = 0.0;
            for (0..4) |k| s += m.p[m.f[f][k]][j];
            fp[f][j] = s / 4.0;
        }
    }

    // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
    for (0..nf) |f| {
        for (0..4) |k| {
            const a = m.f[f][k];
            const b = m.f[f][(k + 1) % 4];
            keys[nk] = @intCast((@min(a, b) * 1000 + @max(a, b)) * 1000 + f);
            nk += 1;
        }
    }
    std.mem.sort(u32, keys[0..nk], {}, std.sort.asc(u32));
    var i: usize = 0;
    while (i < nk) {
        elo[ne] = keys[i] / 1000000;
        ehi[ne] = keys[i] / 1000 % 1000;
        ef1[ne] = keys[i] % 1000;
        if (i + 1 < nk and keys[i + 1] / 1000 == keys[i] / 1000) {
            ef2[ne] = keys[i + 1] % 1000;
            i += 2;
        } else {
            ef2[ne] = ef1[ne];
            i += 1;
        }
        for (0..3) |j| {
            const s = m.p[elo[ne]][j] + m.p[ehi[ne]][j];
            ec[ne][j] = s / 2.0;
            const t = fp[ef1[ne]][j] + fp[ef2[ne]][j];
            const cfp = t / 2.0;
            const u = ec[ne][j] + cfp;
            ep[ne][j] = u / 2.0;
        }
        ne += 1;
    }

    // sums of the face points and of the edge centers around each point
    for (0..nf) |f| {
        for (0..4) |k| {
            const v = m.f[f][k];
            for (0..3) |j| tf[v][j] = tf[v][j] + fp[f][j];
            cf[v] += 1;
        }
    }
    for (0..ne) |e| {
        for ([2]usize{ elo[e], ehi[e] }) |v| {
            for (0..3) |j| te[v][j] = te[v][j] + ec[e][j];
            ce[v] += 1;
        }
    }

    // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
    for (0..np) |v| {
        const n: f64 = @floatFromInt(cf[v]);
        const m1 = (n - 3.0) / n;
        const m2 = 1.0 / n;
        const m3 = 2.0 / n;
        for (0..3) |j| {
            const afp = tf[v][j] / n;
            const ame = te[v][j] / @as(f64, @floatFromInt(ce[v]));
            const p1 = m.p[v][j] * m1;
            const p2 = afp * m2;
            const p3 = ame * m3;
            const p4 = p1 + p2;
            o.p[v][j] = p4 + p3;
        }
    }
    for (0..nf) |f| o.p[np + f] = fp[f];
    for (0..ne) |e| o.p[np + nf + e] = ep[e];
    o.np = np + nf + ne;

    // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
    for (0..nf) |f| {
        var q: [4]usize = undefined;
        var ed: [4]usize = undefined;
        for (0..4) |k| {
            const a = m.f[f][k];
            const b = m.f[f][(k + 1) % 4];
            const lo = @min(a, b);
            const hi = @max(a, b);
            q[k] = a;
            for (0..ne) |e| {
                if (elo[e] == lo and ehi[e] == hi) {
                    ed[k] = np + nf + e;
                    break;
                }
            }
        }
        for (0..4) |k| {
            o.f[4 * f + k] = .{ q[k], ed[k], np + f, ed[(k + 3) % 4] };
        }
    }
    o.nf = 4 * nf;
}

pub fn main(init: std.process.Init) !void {
    var buf: [65536]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var a = Mesh{};
    var b = Mesh{};
    const cube = [8][3]f64{
        .{ -1.0, 1.0, 1.0 },  .{ -1.0, -1.0, 1.0 },  .{ 1.0, -1.0, 1.0 },   .{ 1.0, 1.0, 1.0 },
        .{ 1.0, -1.0, -1.0 }, .{ 1.0, 1.0, -1.0 },   .{ -1.0, -1.0, -1.0 }, .{ -1.0, 1.0, -1.0 },
    };
    const quads = [6][4]usize{
        .{ 0, 1, 2, 3 }, .{ 3, 2, 4, 5 }, .{ 5, 4, 6, 7 }, .{ 7, 0, 3, 5 }, .{ 7, 6, 1, 0 }, .{ 6, 1, 2, 4 },
    };
    for (cube, 0..) |p, i| a.p[i] = p;
    for (quads, 0..) |q, i| a.f[i] = q;
    a.np = 8;
    a.nf = 6;
    var cur = &a;
    var nxt = &b;

    try w.writeAll("Catmull-Clark subdivision of a cube, 2 iterations\n");
    for (0..2) |it| {
        subdivide(cur, nxt);
        const t = cur;
        cur = nxt;
        nxt = t;
        try w.print("iteration {d}: {d} points, {d} faces\n", .{ it + 1, cur.np, cur.nf });
    }
    try w.writeAll("points\n");
    var b0: [64]u8 = undefined;
    var b1: [64]u8 = undefined;
    var b2: [64]u8 = undefined;
    for (0..cur.np) |i| {
        try w.print("{d} {s} {s} {s}\n", .{ i, fmt(cur.p[i][0], &b0), fmt(cur.p[i][1], &b1), fmt(cur.p[i][2], &b2) });
    }
    try w.writeAll("faces\n");
    for (0..cur.nf) |i| {
        try w.print("{d} {d} {d} {d} {d}\n", .{ i, cur.f[i][0], cur.f[i][1], cur.f[i][2], cur.f[i][3] });
    }
    try w.flush();
}
