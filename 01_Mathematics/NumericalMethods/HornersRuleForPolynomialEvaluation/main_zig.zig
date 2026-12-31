// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn horner(coeffs: []const i64, x: i64) i64 {
    var acc: i64 = 0;
    var i = coeffs.len;
    while (i > 0) {
        i -= 1;
        acc = acc * x + coeffs[i];
    }
    return acc;
}

pub fn main(init: std.process.Init) !void {
    var buf: [64]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("{d}\n", .{horner(&.{ -19, 7, -4, 6 }, 3)});
    try w.flush();
}
