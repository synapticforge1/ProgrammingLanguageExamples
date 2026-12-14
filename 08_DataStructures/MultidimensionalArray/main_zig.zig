// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// A 2-D array kept in one flat block; `fortran` selects column-major (order='F') storage.
const Matrix = struct {
    data: [4]i32,
    rows: usize,
    cols: usize,
    fortran: bool,

    fn get(self: Matrix, i: usize, j: usize) i32 {
        return self.data[if (self.fortran) j * self.rows + i else i * self.cols + j];
    }
};

fn printVec(w: *std.Io.Writer, v: []const i32) !void {
    try w.writeAll("[");
    for (v, 0..) |x, k| {
        if (k > 0) try w.writeAll(" ");
        try w.print("{d}", .{x});
    }
    try w.writeAll("]");
}

fn printMatrix(w: *std.Io.Writer, name: []const u8, m: Matrix) !void {
    try w.print("{s}:\n", .{name});
    for (0..m.rows) |i| {
        var row: [2]i32 = undefined;
        for (0..m.cols) |j| row[j] = m.get(i, j);
        try w.writeAll(if (i == 0) "[" else " ");
        try printVec(w, &row);
        try w.writeAll(if (i == m.rows - 1) "]\n" else "\n");
    }
    try w.writeAll("\n");
}

// a.reshape(-1): row by row (C order)
fn reshape(m: Matrix, out: *[4]i32) void {
    var k: usize = 0;
    for (0..m.rows) |i| {
        for (0..m.cols) |j| {
            out[k] = m.get(i, j);
            k += 1;
        }
    }
}

// a.reshape(-1, order='F'): column by column
fn reshapeOrderF(m: Matrix, out: *[4]i32) void {
    var k: usize = 0;
    for (0..m.cols) |j| {
        for (0..m.rows) |i| {
            out[k] = m.get(i, j);
            k += 1;
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const a = Matrix{ .data = .{ 1, 2, 3, 4 }, .rows = 2, .cols = 2, .fortran = false }; // stored 1 2 3 4, row-major
    const b = Matrix{ .data = .{ 1, 3, 2, 4 }, .rows = 2, .cols = 2, .fortran = true }; // same values, stored column-major
    var out: [4]i32 = undefined;

    try printMatrix(w, "a", a);
    try printMatrix(w, "b", b);
    reshape(a, &out);
    try w.writeAll("reshaped a:\n");
    try printVec(w, &out);
    try w.writeAll("\n\n");
    reshape(b, &out);
    try w.writeAll("reshaped b:\n");
    try printVec(w, &out);
    try w.writeAll("\n\n");
    reshapeOrderF(b, &out);
    try w.writeAll("reshaped b order a:\n");
    try printVec(w, &out);
    try w.writeAll("\n");
    try w.flush();
}
