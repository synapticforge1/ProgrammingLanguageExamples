// Rosetta Code: Terminal control/Ringing the terminal bell - https://rosettacode.org/wiki/Terminal_control/Ringing_the_terminal_bell
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [16]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.writeAll("\x07\n");
    try w.flush();
}
