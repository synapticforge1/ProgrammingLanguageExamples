// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const s = [_]i32{ 1, 2, 2, 3, 4, 4, 5 };

    // There is no output as 'prev' is created anew each time
    // around the loop and set explicitly to zero.
    for (s, 0..) |curr, i| {
        var prev: i32 = 0;
        if (i > 0 and curr == prev) try w.print("{d}\n", .{i});
        prev = curr;
    }

    // Now 'gprev' is used and reassigned
    // each time around the loop producing the desired output.
    var gprev: i32 = 0;
    for (s, 0..) |curr, i| {
        if (i > 0 and curr == gprev) try w.print("{d}\n", .{i});
        gprev = curr;
    }
    try w.flush();
}
