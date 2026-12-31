// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n (at most 4 x 4 here). Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74).
const std = @import("std");

const Mat = [4][4]f64;

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
fn r14(x: f64) f64 {
    if (x == 0.0) return 0.0;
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

// the shortest form of the rounded value, with ".0" on a whole number (Python's repr)
fn fmt(x: f64, buf: []u8) []const u8 {
    const s = std.fmt.bufPrint(buf, "{d}", .{r14(x)}) catch unreachable;
    if (std.mem.indexOfScalar(u8, s, '.') == null) {
        buf[s.len] = '.';
        buf[s.len + 1] = '0';
        return buf[0 .. s.len + 2];
    }
    return s;
}

fn printRow(w: *std.Io.Writer, r: []const f64) !void {
    var b: [64]u8 = undefined;
    try w.writeAll("[");
    for (r, 0..) |x, j| {
        if (j > 0) try w.writeAll(", ");
        try w.writeAll(fmt(x, &b));
    }
    try w.writeAll("]\n");
}

// a = u * diag(sigma) * vt
fn svd(m: usize, n: usize, a: Mat, u: *Mat, sigma: *[4]f64, vt: *Mat) void {
    var w: Mat = a;
    var v: Mat = std.mem.zeroes(Mat);
    for (0..n) |i| v[i][i] = 1.0;
    var sweep: usize = 0;
    while (sweep < 100) : (sweep += 1) {
        var off: f64 = 0.0;
        var p: usize = 0;
        while (p + 1 < n) : (p += 1) {
            var q = p + 1;
            while (q < n) : (q += 1) {
                var alpha: f64 = 0.0;
                var beta: f64 = 0.0;
                var gamma: f64 = 0.0;
                for (0..m) |i| {
                    alpha += w[i][p] * w[i][p];
                    beta += w[i][q] * w[i][q];
                    gamma += w[i][p] * w[i][q];
                }
                off = @max(off, @abs(gamma));
                if (alpha == 0.0 or beta == 0.0 or @abs(gamma) <= 1e-14 * @sqrt(alpha * beta)) continue;
                const zeta = (beta - alpha) / (2.0 * gamma);
                const t = std.math.copysign(1.0 / (@abs(zeta) + @sqrt(1.0 + zeta * zeta)), zeta);
                const c = 1.0 / @sqrt(1.0 + t * t);
                const s = c * t;
                for (0..m) |i| {
                    const wp = w[i][p];
                    const wq = w[i][q];
                    w[i][p] = c * wp - s * wq;
                    w[i][q] = s * wp + c * wq;
                }
                for (0..n) |i| {
                    const vp = v[i][p];
                    const vq = v[i][q];
                    v[i][p] = c * vp - s * vq;
                    v[i][q] = s * vp + c * vq;
                }
            }
        }
        if (off < 1e-13) break;
    }
    var sg: [4]f64 = undefined;
    var uu: Mat = std.mem.zeroes(Mat);
    for (0..n) |j| {
        var norm: f64 = 0.0;
        for (0..m) |i| norm += w[i][j] * w[i][j];
        sg[j] = @sqrt(norm);
        if (sg[j] > 0.0) for (0..m) |i| {
            uu[i][j] = w[i][j] / sg[j];
        };
    }
    // order of the columns by singular value, descending (insertion sort, stable)
    var order: [4]usize = undefined;
    for (0..n) |j| {
        var k = j;
        while (k > 0 and sg[order[k - 1]] < sg[j]) {
            order[k] = order[k - 1];
            k -= 1;
        }
        order[k] = j;
    }
    for (0..n) |nj| {
        const oj = order[nj];
        sigma[nj] = sg[oj];
        for (0..m) |i| u[i][nj] = uu[i][oj];
        for (0..n) |i| vt[nj][i] = v[i][oj];
    }
    for (0..n) |j| {
        var first: f64 = 0.0;
        for (0..m) |i| {
            if (@abs(u[i][j]) > 1e-9) {
                first = u[i][j];
                break;
            }
        }
        if (first < 0.0) {
            for (0..m) |i| u[i][j] = -u[i][j];
            for (0..n) |i| vt[j][i] = -vt[j][i];
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const dims = [2][2]usize{ .{ 2, 2 }, .{ 3, 2 } };
    var data: [2]Mat = .{ std.mem.zeroes(Mat), std.mem.zeroes(Mat) };
    data[0][0] = .{ 3, 0, 0, 0 };
    data[0][1] = .{ 4, 5, 0, 0 };
    data[1][0] = .{ 1, 2, 0, 0 };
    data[1][1] = .{ 4, 5, 0, 0 };
    data[1][2] = .{ 5, 3, 0, 0 };
    for (0..2) |idx| {
        const m = dims[idx][0];
        const n = dims[idx][1];
        const a = data[idx];
        var u: Mat = std.mem.zeroes(Mat);
        var vt: Mat = std.mem.zeroes(Mat);
        var sigma: [4]f64 = std.mem.zeroes([4]f64);
        svd(m, n, a, &u, &sigma, &vt);
        if (idx > 0) try w.writeAll("\n");
        try w.print("A ({d} x {d}):\n", .{ m, n });
        for (0..m) |i| try printRow(w, a[i][0..n]);
        try w.writeAll("\nU Factor:\n");
        for (0..m) |i| try printRow(w, u[i][0..n]);
        try w.writeAll("\nSingular Values:\n");
        try printRow(w, sigma[0..n]);
        try w.writeAll("\nVT Factor:\n");
        for (0..n) |i| try printRow(w, vt[i][0..n]);
        var err: f64 = 0.0;
        for (0..m) |i| {
            for (0..n) |j| {
                var sum: f64 = 0.0;
                for (0..n) |k| sum += u[i][k] * sigma[k] * vt[k][j];
                err = @max(err, @abs(sum - a[i][j]));
            }
        }
        try w.print("\nU * Sigma * VT reproduces A: {s}\n", .{if (err < 1e-12) "yes" else "no"});
    }
    try w.flush();
}
