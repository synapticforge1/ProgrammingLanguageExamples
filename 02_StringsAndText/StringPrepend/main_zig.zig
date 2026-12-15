// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var s: []const u8 = "12345678";
    s = try std.fmt.allocPrint(init.arena.allocator(), "0{s}", .{s});
    try w.print("{s}\n", .{s});
    try w.flush();
}
