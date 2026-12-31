// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
const std = @import("std");

const N = 6;
const Matrix = [N][N]f64;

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

// Lower Upper Decomposition (in place); false for a singular matrix
fn ludcmp(A: *Matrix, idx: *[N]usize) bool {
    var vv: [N]f64 = undefined;
    for (0..N) |i| {
        var max: f64 = 0;
        for (0..N) |j| {
            const temp = @abs(A[i][j]);
            if (temp > max) max = temp;
        }
        if (max == 0) return false; // Singular Matrix!
        vv[i] = 1 / max; // Scaling
    }
    const tiny: f64 = 1e-20; // in case pivot element is zero
    var i: usize = 0;
    while (true) : (i += 1) {
        for (0..i) |j| {
            var sum = A[j][i];
            for (0..j) |k| sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
        }
        var jmax: usize = 0;
        var max: f64 = 0;
        for (i..N) |j| {
            var sum = A[j][i];
            for (0..i) |k| sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
            const temp = vv[j] * @abs(sum);
            if (temp >= max) {
                max = temp;
                jmax = j;
            }
        }
        if (i <= jmax) {
            for (0..N) |j| {
                const temp = A[jmax][j];
                A[jmax][j] = A[i][j];
                A[i][j] = temp;
            }
            vv[jmax] = vv[i];
        }
        idx[i] = jmax;
        if (i == N - 1) break;
        var temp = A[i][i];
        if (temp == 0) {
            temp = tiny;
            A[i][i] = temp;
        }
        temp = 1 / temp;
        for (i + 1..N) |j| A[j][i] *= temp;
    }
    return true;
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
fn lubksb(A: *const Matrix, idx: *const [N]usize, b: *[N]f64) void {
    var ii: isize = -1;
    for (0..N) |i| {
        const ix = idx[i];
        var sum = b[ix];
        b[ix] = b[i];
        if (ii > -1) {
            var j: usize = @intCast(ii);
            while (j < i) : (j += 1) sum -= A[i][j] * b[j];
        } else if (sum != 0) {
            ii = @intCast(i);
        }
        b[i] = sum;
    }
    var i: usize = N;
    while (i > 0) {
        i -= 1;
        var sum = b[i];
        for (i + 1..N) |j| sum -= A[i][j] * b[j];
        b[i] = sum / A[i][i];
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var A: Matrix = .{
        .{ 1.00, 0.00, 0.00, 0.00, 0.00, 0.00 },
        .{ 1.00, 0.63, 0.39, 0.25, 0.16, 0.10 },
        .{ 1.00, 1.26, 1.58, 1.98, 2.49, 3.13 },
        .{ 1.00, 1.88, 3.55, 6.70, 12.62, 23.80 },
        .{ 1.00, 2.51, 6.32, 15.88, 39.90, 100.28 },
        .{ 1.00, 3.14, 9.87, 31.01, 97.41, 306.02 },
    };
    var b: [N]f64 = .{ -0.01, 0.61, 0.91, 0.99, 0.60, 0.02 };
    var idx: [N]usize = undefined;
    if (!ludcmp(&A, &idx)) return;
    lubksb(&A, &idx, &b);
    try w.writeAll("[");
    for (b, 0..) |x, i| {
        var s: [64]u8 = undefined;
        if (i > 0) try w.writeAll(", ");
        try w.writeAll(fmt(x, &s));
    }
    try w.writeAll("]\n");
    try w.flush();
}
