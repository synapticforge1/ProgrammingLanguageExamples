// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig's standard library has no XML parser, so a small hand-written tag search (plain elements and attributes
// only) stands in for the three XPath queries.
const std = @import("std");

var doc: []const u8 = "";

// The next "<tag" start tag at or after `from`; the name must end there (space, '>' or '/').
fn findOpen(tag: []const u8, from: usize) ?usize {
    var p = from;
    while (std.mem.indexOfScalarPos(u8, doc, p, '<')) |q| {
        const e = q + 1 + tag.len;
        if (e < doc.len and std.mem.eql(u8, doc[q + 1 .. e], tag) and std.mem.indexOfScalar(u8, " >/\n\t\r", doc[e]) != null) return q;
        p = q + 1;
    }
    return null;
}

// The value of attribute `name` in the start tag at `open`.
fn attribute(open: usize, comptime name: []const u8) []const u8 {
    const end = std.mem.indexOfScalarPos(u8, doc, open, '>').?;
    const key = " " ++ name ++ "=\"";
    const a = std.mem.indexOfPos(u8, doc, open, key) orelse return "";
    if (a > end) return "";
    const from = a + key.len;
    return doc[from..std.mem.indexOfScalarPos(u8, doc, from, '"').?];
}

// The text between the start tag at `open` and the next '<' (the text() of a leaf element).
fn innerText(open: usize) []const u8 {
    const from = std.mem.indexOfScalarPos(u8, doc, open, '>').? + 1;
    return doc[from..std.mem.indexOfScalarPos(u8, doc, from, '<').?];
}

pub fn main(init: std.process.Init) !void {
    var obuf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &obuf);
    const w = &fw.interface;

    var fbuf: [8192]u8 = undefined;
    const cwd = std.Io.Dir.cwd();
    doc = try cwd.readFile(init.io, "rsc/test3.xml", &fbuf);

    // //item[1]: the first item
    const item = findOpen("item", 0).?;
    try w.print("For the first item :  upc = {s} and stock = {s}\n", .{ attribute(item, "upc"), attribute(item, "stock") });

    // //price/text()
    try w.print("\nThe prices of each item are : ", .{});
    var p = findOpen("price", 0);
    while (p) |at| : (p = findOpen("price", at + 1)) {
        try w.print("{s}  ", .{innerText(at)});
    }
    try w.print("\n", .{});

    // //name
    try w.print("\nThe names of each item are as follows :\n", .{});
    var n = findOpen("name", 0);
    while (n) |at| : (n = findOpen("name", at + 1)) {
        try w.print("  {s}\n", .{innerText(at)});
    }
    try w.flush();
}
