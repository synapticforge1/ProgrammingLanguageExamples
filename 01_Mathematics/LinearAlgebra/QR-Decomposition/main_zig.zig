// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Mat = struct {
    r: usize,
    c: usize,
    d: []f64,

    fn init(al: std.mem.Allocator, r: usize, c: usize) !Mat {
        const d = try al.alloc(f64, r * c);
        @memset(d, 0.0);
        return .{ .r = r, .c = c, .d = d };
    }

    fn at(self: Mat, i: usize, j: usize) f64 {
        return self.d[i * self.c + j];
    }

    fn set(self: Mat, i: usize, j: usize, v: f64) void {
        self.d[i * self.c + j] = v;
    }
};

fn eye(al: std.mem.Allocator, n: usize) !Mat {
    const a = try Mat.init(al, n, n);
    for (0..n) |i| a.set(i, i, 1.0);
    return a;
}

fn matmul(al: std.mem.Allocator, a: Mat, b: Mat) !Mat {
    const c = try Mat.init(al, a.r, b.c);
    for (0..a.r) |i| {
        for (0..b.c) |j| {
            for (0..b.r) |k| c.set(i, j, c.at(i, j) + a.at(i, k) * b.at(k, j));
        }
    }
    return c;
}

// H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
fn makeHouseholder(al: std.mem.Allocator, a: []const f64) !Mat {
    var s: f64 = 0.0;
    for (a) |x| s += x * x;
    const norm = @sqrt(s);
    const d = a[0] + (if (a[0] >= 0) norm else -norm);
    const v = try al.alloc(f64, a.len);
    for (a, 0..) |x, i| v[i] = x / d;
    v[0] = 1.0;
    var vv: f64 = 0.0;
    for (v) |x| vv += x * x;
    const h = try eye(al, a.len);
    for (0..a.len) |i| {
        for (0..a.len) |j| h.set(i, j, h.at(i, j) - (2 / vv) * v[i] * v[j]);
    }
    return h;
}

const QR = struct { q: Mat, r: Mat };

fn qr(al: std.mem.Allocator, a0: Mat) !QR {
    const m = a0.r;
    const n = a0.c;
    var a = a0;
    var q = try eye(al, m);
    const iters: usize = if (m == n) n - 1 else n;
    for (0..iters) |i| {
        const h = try eye(al, m);
        const col = try al.alloc(f64, m - i);
        for (0..m - i) |k| col[k] = a.at(i + k, i);
        const sub = try makeHouseholder(al, col);
        for (0..m - i) |r| {
            for (0..m - i) |c| h.set(i + r, i + c, sub.at(r, c));
        }
        q = try matmul(al, q, h);
        a = try matmul(al, h, a);
    }
    return .{ .q = q, .r = a };
}

fn polyfit(al: std.mem.Allocator, x: []const f64, y: []const f64, n: usize) ![]f64 {
    const a = try Mat.init(al, x.len, n + 1);
    for (0..x.len) |i| {
        var p: f64 = 1.0;
        for (0..n + 1) |j| {
            a.set(i, j, p);
            p *= x[i];
        }
    }
    // least squares by QR
    const res = try qr(al, a);
    const nn = res.r.c;
    const qtb = try al.alloc(f64, nn);
    for (0..nn) |i| {
        var s: f64 = 0.0;
        for (0..res.q.r) |k| s += res.q.at(k, i) * y[k];
        qtb[i] = s;
    }
    const sol = try al.alloc(f64, nn);
    var i: usize = nn;
    while (i > 0) {
        i -= 1;
        var s: f64 = 0.0;
        for (i + 1..nn) |j| s += res.r.at(i, j) * sol[j];
        sol[i] = (qtb[i] - s) / res.r.at(i, i);
    }
    return sol;
}

// Python repr of round(x, 6); -0.0 shows as 0.0
fn fmtNum(buf: []u8, x: f64) ![]const u8 {
    var s = try std.fmt.bufPrint(buf, "{d:.6}", .{x});
    while (s[s.len - 1] == '0' and s[s.len - 2] != '.') s = s[0 .. s.len - 1];
    if (std.mem.eql(u8, s, "-0.0")) return "0.0";
    return s;
}

fn showRow(w: *std.Io.Writer, row: []const f64) !void {
    var buf: [64]u8 = undefined;
    try w.writeAll("[");
    for (row, 0..) |v, j| {
        if (j > 0) try w.writeAll(" ");
        try w.writeAll(try fmtNum(&buf, v));
    }
    try w.writeAll("]\n");
}

fn show(w: *std.Io.Writer, m: Mat) !void {
    for (0..m.r) |i| try showRow(w, m.d[i * m.c .. (i + 1) * m.c]);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const al = init.arena.allocator();

    const a = try Mat.init(al, 3, 3);
    const data = [_]f64{ 12, -51, 4, 6, 167, -68, -4, 24, -41 };
    @memcpy(a.d, &data);
    const res = try qr(al, a);
    try w.writeAll("q:\n");
    try show(w, res.q);
    try w.writeAll("r:\n");
    try show(w, res.r);

    const x = [_]f64{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 };
    const y = [_]f64{ 1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321 };
    try w.writeAll("\npolyfit:\n");
    try showRow(w, try polyfit(al, &x, &y, 2));
    try w.flush();
}
