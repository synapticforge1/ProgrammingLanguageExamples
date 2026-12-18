// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig's standard library has no XML writer, so the elements are written by hand with entity substitution.
const std = @import("std");

const names = [_][]const u8{ "April", "Tam O'Shanter", "Emily" };
const remarks = [_][]const u8{
    "Bubbly: I'm > Tam and <= Emily",
    "Burns: \"When chapman billies leave the street ...\"",
    "Short & shrift",
};

// Write s with the XML entities substituted; quotes only inside attribute values.
fn putEscaped(w: *std.Io.Writer, s: []const u8, in_attribute: bool) !void {
    for (s) |c| switch (c) {
        '&' => try w.writeAll("&amp;"),
        '<' => try w.writeAll("&lt;"),
        '>' => try w.writeAll("&gt;"),
        '"' => if (in_attribute) try w.writeAll("&quot;") else try w.writeByte('"'),
        else => try w.writeByte(c),
    };
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.writeAll("<CharacterRemarks>\n");
    for (names, remarks) |name, remark| {
        try w.writeAll("    <Character name=\"");
        try putEscaped(w, name, true);
        try w.writeAll("\">");
        try putEscaped(w, remark, false);
        try w.writeAll("</Character>\n");
    }
    try w.writeAll("</CharacterRemarks>\n");
    try w.flush();
}
