// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const N = 4; // the largest matrix; example 1 uses the top-left 3x3
const Matrix = [N][N]f64;

fn matrixMultiply(n: usize, a: *const Matrix, b: *const Matrix) Matrix {
    var result: Matrix = std.mem.zeroes(Matrix);
    for (0..n) |i| {
        for (0..n) |j| {
            for (0..n) |k| {
                result[i][j] += a[i][k] * b[k][j];
            }
        }
    }
    return result;
}

fn pivotize(n: usize, m: *const Matrix) Matrix {
    var im: Matrix = std.mem.zeroes(Matrix);
    for (0..n) |i| im[i][i] = 1.0;
    for (0..n) |i| {
        var max_val = m[i][i];
        var row = i;
        for (i..n) |j| {
            if (m[j][i] > max_val) {
                max_val = m[j][i];
                row = j;
            }
        }
        if (i != row) {
            const t = im[i];
            im[i] = im[row];
            im[row] = t;
        }
    }
    return im;
}

const LU = struct { l: Matrix, u: Matrix, p: Matrix };

fn lu(n: usize, a: *const Matrix) LU {
    var l: Matrix = std.mem.zeroes(Matrix);
    var u: Matrix = std.mem.zeroes(Matrix);
    const p = pivotize(n, a);
    const a2 = matrixMultiply(n, &p, a);

    for (0..n) |j| {
        l[j][j] = 1.0;
        for (0..j + 1) |i| {
            var s1: f64 = 0.0;
            for (0..i) |k| s1 += u[k][j] * l[i][k];
            u[i][j] = a2[i][j] - s1;
        }
        for (j..n) |i| {
            var s2: f64 = 0.0;
            for (0..j) |k| s2 += u[k][j] * l[i][k];
            l[i][j] = (a2[i][j] - s2) / u[j][j];
        }
    }
    return .{ .l = l, .u = u, .p = p };
}

// the title, then each row as "[ a  b  c ]" with every value fixed to prec decimals and right-aligned to width
fn printMatrix(w: *std.Io.Writer, title: []const u8, n: usize, m: *const Matrix, width: usize, prec: usize) !void {
    try w.print("\n{s}\n", .{title});
    for (0..n) |i| {
        try w.writeAll("[ ");
        for (0..n) |j| {
            if (j > 0) try w.writeAll("  ");
            try w.printFloat(m[i][j], .{ .mode = .decimal, .precision = prec, .width = width, .alignment = .right });
        }
        try w.writeAll(" ]\n");
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var a1: Matrix = std.mem.zeroes(Matrix);
    const d1 = [3][3]f64{ .{ 1, 3, 5 }, .{ 2, 4, 7 }, .{ 1, 1, 0 } };
    for (0..3) |i| for (0..3) |j| {
        a1[i][j] = d1[i][j];
    };
    const r1 = lu(3, &a1);
    try w.writeAll("EXAMPLE 1:-\n");
    try printMatrix(w, "A:", 3, &a1, 1, 0);
    try printMatrix(w, "L:", 3, &r1.l, 7, 5);
    try printMatrix(w, "U:", 3, &r1.u, 8, 5);
    try printMatrix(w, "P:", 3, &r1.p, 1, 0);

    const a2: Matrix = .{
        .{ 11, 9, 24, 2 },
        .{ 1, 5, 2, 6 },
        .{ 3, 17, 18, 1 },
        .{ 2, 5, 7, 1 },
    };
    const r2 = lu(4, &a2);
    try w.writeAll("\nEXAMPLE 2:-\n");
    try printMatrix(w, "A:", 4, &a2, 2, 0);
    try printMatrix(w, "L:", 4, &r2.l, 7, 5);
    try printMatrix(w, "U:", 4, &r2.u, 8, 5);
    try printMatrix(w, "P:", 4, &r2.p, 1, 0);
    try w.flush();
}
