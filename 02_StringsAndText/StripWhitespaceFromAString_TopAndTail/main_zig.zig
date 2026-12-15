// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const whitespace = " \t\n\r\x0b\x0c";

fn show(w: *std.Io.Writer, s: []const u8) !void {
    try w.writeByte('\'');
    for (s) |c| switch (c) {
        '\t' => try w.writeAll("\\t"),
        '\r' => try w.writeAll("\\r"),
        '\n' => try w.writeAll("\\n"),
        else => try w.writeByte(c),
    };
    try w.writeAll("'\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const s = " \t \r \n String with spaces  \t  \r  \n  ";
    try show(w, s);
    try show(w, std.mem.trimStart(u8, s, whitespace));
    try show(w, std.mem.trimEnd(u8, s, whitespace));
    try show(w, std.mem.trim(u8, s, whitespace));
    try w.flush();
}
