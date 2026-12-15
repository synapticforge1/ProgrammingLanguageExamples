// Rosetta Code: String append - https://rosettacode.org/wiki/String_append
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var s: std.ArrayList(u8) = .empty;
    defer s.deinit(init.gpa);
    try s.appendSlice(init.gpa, "12345678");
    try s.appendSlice(init.gpa, "9!");

    try w.print("{s}\n", .{s.items});
    try w.flush();
}
