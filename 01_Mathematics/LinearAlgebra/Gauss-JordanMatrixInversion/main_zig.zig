// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const N = 3;

// Reduced row echelon form of an N x 2N matrix, in place.
fn toReducedRowEchelonForm(m: *[N][2 * N]f64) void {
    var lead: usize = 0;
    const row_count = N;
    const col_count = 2 * N;
    var r: usize = 0;
    while (r < row_count) : (r += 1) {
        if (col_count <= lead) return;
        var i = r;
        while (m[i][lead] == 0) {
            i += 1;
            if (row_count == i) {
                i = r;
                lead += 1;
                if (col_count == lead) return;
            }
        }
        const tmp = m[i];
        m[i] = m[r];
        m[r] = tmp;
        const div = m[r][lead];
        if (div != 0) {
            for (0..col_count) |j| m[r][j] /= div;
        }
        for (0..row_count) |k| {
            if (k != r) {
                const mult = m[k][lead];
                for (0..col_count) |j| m[k][j] -= m[r][j] * mult;
            }
        }
        lead += 1;
    }
}

fn inverse(a: [N][N]f64) [N][N]f64 {
    var aug: [N][2 * N]f64 = undefined;
    for (0..N) |i| {
        for (0..N) |j| {
            aug[i][j] = a[i][j];
            aug[i][j + N] = if (i == j) 1.0 else 0.0;
        }
    }
    toReducedRowEchelonForm(&aug);
    var inv: [N][N]f64 = undefined;
    for (0..N) |i| {
        for (0..N) |j| inv[i][j] = aug[i][j + N];
    }
    return inv;
}

fn printf(w: *std.Io.Writer, m: [N][N]f64, title: []const u8) !void {
    try w.print("{s}\n\n", .{title});
    for (0..N) |r| {
        try w.writeAll(if (r == 0) "[[" else " [");
        for (0..N) |c| {
            if (c > 0) try w.writeAll(" ");
            try w.print("{d:10.6}", .{m[r][c]});
        }
        try w.writeAll(if (r == N - 1) "]]\n" else "]\n");
    }
    try w.writeAll("\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const a = [N][N]f64{
        .{ 1.0, 2.0, 3.0 },
        .{ 4.0, 1.0, 6.0 },
        .{ 7.0, 8.0, 9.0 },
    };
    try printf(w, inverse(a), "Inverse of A is :");

    const b = [N][N]f64{
        .{ 2.0, -1.0, 0.0 },
        .{ -1.0, 2.0, -1.0 },
        .{ 0.0, -1.0, 2.0 },
    };
    try printf(w, inverse(b), "Inverse of B is :");
    try w.flush();
}
