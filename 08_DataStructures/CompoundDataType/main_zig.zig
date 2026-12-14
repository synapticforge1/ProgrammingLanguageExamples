// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Point = struct {
    x: f64,
    y: f64,
};

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const p = Point{ .x = 1.0, .y = 2.5 };
    try w.print("x={d:.1}, y={d:.1}\n", .{ p.x, p.y });
    try w.flush();
}
