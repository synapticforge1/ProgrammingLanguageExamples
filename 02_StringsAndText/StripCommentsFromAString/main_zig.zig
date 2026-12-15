// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn removeComments(line_in: []const u8, sep: []const u8) []const u8 {
    var line = line_in;
    for (sep) |s| {
        if (std.mem.indexOfScalar(u8, line, s)) |i| {
            line = line[0..i];
        }
    }
    return std.mem.trim(u8, line, " \t\r\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("{s}\n", .{removeComments("apples ; pears # and bananas", ";#")});
    try w.print("{s}\n", .{removeComments("apples ; pears # and bananas", "!")});
    try w.flush();
}
