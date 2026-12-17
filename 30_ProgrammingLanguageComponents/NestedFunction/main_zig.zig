// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no nested functions or closures, so the inner function is a method of a struct that holds the outer
// function's counter and separator.
const std = @import("std");

const List = struct {
    counter: u32 = 1,
    separator: []const u8,

    fn makeItem(self: *List, w: *std.Io.Writer, item: []const u8) !void {
        try w.print("{d}{s}{s}\n", .{ self.counter, self.separator, item });
        self.counter += 1;
    }
};

fn makeList(w: *std.Io.Writer, separator: []const u8) !void {
    var list = List{ .separator = separator };
    try list.makeItem(w, "first");
    try list.makeItem(w, "second");
    try list.makeItem(w, "third");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try makeList(w, ". ");
    try w.flush();
}
