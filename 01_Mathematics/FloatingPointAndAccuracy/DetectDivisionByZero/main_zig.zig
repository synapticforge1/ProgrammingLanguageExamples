// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// std.math.divTrunc returns error.DivisionByZero instead of trapping.
fn divCheck(x: i32, y: i32) ?i32 {
    return std.math.divTrunc(i32, x, y) catch null;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const cases = [_][2]i32{ .{ 0, 40 }, .{ 40, 0 } };
    for (cases) |c| {
        if (divCheck(c[0], c[1]) != null) {
            const q = @as(f64, @floatFromInt(c[0])) / @as(f64, @floatFromInt(c[1]));
            try w.print("{d:.1}\n", .{q});
        } else {
            try w.print("Attempt to divide by zero\n", .{});
        }
    }
    try w.flush();
}
