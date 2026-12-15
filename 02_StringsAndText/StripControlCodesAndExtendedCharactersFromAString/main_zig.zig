// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const s = "\x08a\x00b\n\rc\x0cd\u{c3}";
    // the UTF-8 bytes of U+00C3 are 0xC3 0x83: kept by the controls-only scan, both above 126 so stripped by the second
    for (s) |c| {
        if (31 < c and c != 127) try w.writeByte(c);
    }
    try w.writeByte('\n');
    for (s) |c| {
        if (31 < c and c < 127) try w.writeByte(c);
    }
    try w.writeByte('\n');
    try w.flush();
}
