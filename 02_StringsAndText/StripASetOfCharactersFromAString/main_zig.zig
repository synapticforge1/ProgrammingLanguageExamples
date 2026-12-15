// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn stripChars(out: []u8, string: []const u8, chars: []const u8) []u8 {
    var n: usize = 0;
    for (string) |ch| {
        if (std.mem.indexOfScalar(u8, chars, ch) == null) {
            out[n] = ch;
            n += 1;
        }
    }
    return out[0..n];
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var tmp: [128]u8 = undefined;
    const s = stripChars(&tmp, "She was a soul stripper. She took my heart!", "aei");
    try w.print("{s}\n", .{s});
    try w.flush();
}
