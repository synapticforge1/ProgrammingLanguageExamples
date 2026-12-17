// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.writeAll("\x1b[?1049h\x1b[H\n");
    try w.writeAll("Alternate buffer!\n");
    var i: u8 = 5;
    while (i > 0) : (i -= 1) {
        try w.print("Going back in: {d}\n", .{i});
    }
    try w.writeAll("\x1b[?1049l\n");
    try w.flush();
}
