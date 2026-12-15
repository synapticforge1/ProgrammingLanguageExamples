// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [64]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const u = "abcdé";
    // a Zig string is bytes; the UTF-8 view decodes code points
    var it = (try std.unicode.Utf8View.init(u)).iterator();
    var last: u21 = 0;
    while (it.nextCodepoint()) |cp| last = cp;
    try w.print("{d}\n", .{last});
    try w.flush();
}
