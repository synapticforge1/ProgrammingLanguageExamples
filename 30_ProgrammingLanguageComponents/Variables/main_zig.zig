// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig is statically typed: example1 cannot refer to a string later, so a second variable holds "goodbye".
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const example1: i32 = 3;
    const example2: f64 = 3.0;
    const example3: bool = true;
    const example4: []const u8 = "hello";
    try w.print("{d} {d:.1} {s} {s}\n", .{ example1, example2, if (example3) "True" else "False", example4 });

    const example1_text: []const u8 = "goodbye";
    try w.print("{s} {d:.1} {s} {s}\n", .{ example1_text, example2, if (example3) "True" else "False", example4 });
    try w.flush();
}
