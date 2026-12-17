// Rosetta Code: Terminal control/Inverse video - https://rosettacode.org/wiki/Terminal_control/Inverse_video
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("\x1b[7mReversed\x1b[m Normal\n", .{});
    try w.flush();
}
