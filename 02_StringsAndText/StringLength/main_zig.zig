// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer). See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const strings = [_][]const u8{ "Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢" };
    for (strings) |s| {
        const cnt_codepts_utf8 = try std.unicode.utf8CountCodepoints(s);
        const cnt_bytes_utf8 = s.len;
        try w.print("{s}: {d} bytes, {d} characters\n", .{ s, cnt_bytes_utf8, cnt_codepts_utf8 });
    }
    try w.flush();
}
