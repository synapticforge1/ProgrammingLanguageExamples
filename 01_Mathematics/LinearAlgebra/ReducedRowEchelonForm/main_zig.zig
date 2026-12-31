// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn toReducedRowEchelonForm(M: *[3][4]f64) void {
    const rowCount = 3;
    const columnCount = 4;
    var lead: usize = 0;
    var r: usize = 0;
    while (r < rowCount) : (r += 1) {
        if (lead >= columnCount) return;
        var i: usize = r;
        while (M[i][lead] == 0) {
            i += 1;
            if (i == rowCount) {
                i = r;
                lead += 1;
                if (columnCount == lead) return;
            }
        }
        const t = M[i];
        M[i] = M[r];
        M[r] = t;
        var lv = M[r][lead];
        for (&M[r]) |*x| x.* = x.* / lv;
        i = 0;
        while (i < rowCount) : (i += 1) {
            if (i != r) {
                lv = M[i][lead];
                for (0..columnCount) |j| M[i][j] = M[i][j] - lv * M[r][j];
            }
        }
        lead += 1;
    }
}

// the values are whole numbers, so one decimal prints them exactly; a negative zero keeps its sign
fn writeNum(w: *std.Io.Writer, x: f64) !void {
    if (x == 0 and std.math.signbit(x)) {
        try w.writeAll("-0.0");
    } else {
        try w.print("{d:.1}", .{x});
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var mtx = [3][4]f64{
        .{ 1, 2, -1, -4 },
        .{ 2, 3, -1, -11 },
        .{ -2, 0, -3, 22 },
    };
    toReducedRowEchelonForm(&mtx);
    for (mtx) |rw| {
        try w.writeAll("[");
        for (rw, 0..) |v, j| {
            if (j > 0) try w.writeAll(", ");
            try writeNum(w, v);
        }
        try w.writeAll("]\n");
    }
    try w.flush();
}
