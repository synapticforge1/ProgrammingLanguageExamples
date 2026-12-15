// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Transliterated from main_d.d (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const words = [_][]const u8{ "knights", "socks", "brooms" };
    for (words) |s| {
        // strip first character, strip last character, strip both
        try w.print("['{s}', '{s}', '{s}']\n", .{ s[1..], s[0 .. s.len - 1], s[1 .. s.len - 1] });
    }
    try w.flush();
}
