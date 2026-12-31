// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn sumBelowMainDiagonal(matrix: []const [5]i32) i32 {
    var sum: i32 = 0;
    var row: usize = 1;
    while (row < matrix.len) : (row += 1) {
        var col: usize = 0;
        while (col < row) : (col += 1) {
            sum += matrix[row][col];
        }
    }
    return sum;
}

pub fn main(init: std.process.Init) !void {
    var buf: [64]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const matrix = [_][5]i32{
        .{ 1, 3, 7, 8, 10 },
        .{ 2, 4, 16, 14, 4 },
        .{ 3, 1, 9, 18, 11 },
        .{ 12, 14, 17, 18, 20 },
        .{ 7, 1, 3, 9, 5 },
    };
    try w.print("{d}\n", .{sumBelowMainDiagonal(&matrix)});
    try w.flush();
}
