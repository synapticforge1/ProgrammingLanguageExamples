// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no regex library: this is a small hand-written matcher for exactly the two patterns used,
// "string$" (literal suffix) and " a " (literal text), not a regular expression engine.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const t1 = "This is a string";
    const ss = " another ";

    // pattern "string$"
    if (std.mem.endsWith(u8, t1, "string")) {
        try w.print("Ends with string.\n", .{});
    }

    // pattern " a ": replace the first match
    if (std.mem.indexOf(u8, t1, " a ")) |so| {
        const eo = so + " a ".len;
        try w.print("{s}{s}{s}\n", .{ t1[0..so], ss, t1[eo..] });
    } else {
        try w.print("{s}\n", .{t1});
    }
    try w.flush();
}
