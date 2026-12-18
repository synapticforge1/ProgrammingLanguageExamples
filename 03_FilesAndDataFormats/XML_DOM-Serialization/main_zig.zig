// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig's standard library has no XML module, so a small hand-written DOM and serializer are used.
const std = @import("std");

// A minimal DOM: an element has a name, text and child elements.
const Node = struct {
    name: []const u8,
    text: []const u8 = "",
    children: []const Node = &.{},
};

// Pretty-print like Python's minidom: text-only elements stay on one line.
fn serialize(w: *std.Io.Writer, n: Node, depth: usize) !void {
    try w.splatByteAll(' ', 4 * depth);
    if (n.children.len == 0) {
        try w.print("<{s}>{s}</{s}>\n", .{ n.name, n.text, n.name });
        return;
    }
    try w.print("<{s}>\n", .{n.name});
    for (n.children) |c| try serialize(w, c, depth + 1);
    try w.splatByteAll(' ', 4 * depth);
    try w.print("</{s}>\n", .{n.name});
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const root = Node{ .name = "root", .children = &.{Node{ .name = "element", .text = "Some text here" }} };
    try w.writeAll("<?xml version=\"1.0\" ?>\n");
    try serialize(w, root, 0);
    try w.flush();
}
