// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data (the four matrices of main_py.py) and its output format: stdout through a buffered writer (std.debug.print writes to stderr) and {d:.1}, so a whole number shows as 12.0 like Python. See ATTRIBUTION.md.
const std = @import("std");

fn show(w: *std.Io.Writer, comptime N: usize, matrix: *const [N][N]f64) !void {
    try w.print("m{d} -> \n", .{N});
    try w.print("  determinant = {d:.1}\n", .{determinant(N, matrix)});
    try w.print("  permanent   = {d:.1}\n\n", .{permanent(N, matrix)});
}

pub fn main(init: std.process.Init) !void {
    var m1 = [_][1]f64{
        [_]f64{1.0},
    };

    var m2 = [_][2]f64{
        [_]f64{ 1.0, 2.0 },
        [_]f64{ 3.0, 4.0 },
    };

    var m3 = [_][3]f64{
        [_]f64{ 2.0, 9.0, 4.0 },
        [_]f64{ 7.0, 5.0, 3.0 },
        [_]f64{ 6.0, 1.0, 8.0 },
    };

    var m4 = [_][4]f64{
        [_]f64{ 1.0, 2.0, 3.0, 4.0 },
        [_]f64{ 4.0, 5.0, 6.0, 7.0 },
        [_]f64{ 7.0, 8.0, 9.0, 10.0 },
        [_]f64{ 10.0, 11.0, 12.0, 13.0 },
    };

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try show(w, 1, &m1);
    try show(w, 2, &m2);
    try show(w, 3, &m3);
    try show(w, 4, &m4);
    try w.flush();
}

fn minor(comptime N: usize, a: *const [N][N]f64, x: usize, y: usize) [N - 1][N - 1]f64 {
    var out_mat: [N - 1][N - 1]f64 = undefined;

    var out_i: usize = 0;
    var i: usize = 0;
    while (i < N) : (i += 1) {
        if (i == x) continue;

        var out_j: usize = 0;
        var j: usize = 0;
        while (j < N) : (j += 1) {
            if (j == y) continue;

            out_mat[out_i][out_j] = a[i][j];
            out_j += 1;
        }
        out_i += 1;
    }

    return out_mat;
}

fn determinant(comptime N: usize, matrix: *const [N][N]f64) f64 {
    if (N == 1) {
        return matrix[0][0];
    }

    var sign: f64 = 1.0;
    var sum: f64 = 0.0;

    for (0..N) |i| {
        const m = minor(N, matrix, 0, i);
        sum += sign * matrix[0][i] * determinant(N - 1, &m);
        sign *= -1.0;
    }

    return sum;
}

fn permanent(comptime N: usize, matrix: *const [N][N]f64) f64 {
    if (N == 1) {
        return matrix[0][0];
    }

    var sum: f64 = 0.0;

    for (0..N) |i| {
        const m = minor(N, matrix, 0, i);
        sum += matrix[0][i] * permanent(N - 1, &m);
    }

    return sum;
}
