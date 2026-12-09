// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// One fixed table of numbers (rows 1-5, columns X, Y, Z) instead of random values.
const data = [5][3]u32{
    .{ 4821, 7305, 1962 }, .{ 9140, 2577, 6038 }, .{ 3316, 8891, 5724 },
    .{ 7059, 1483, 9276 }, .{ 2648, 6512, 3897 },
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("<table>\n<tr><th></th><th>X</th><th>Y</th><th>Z</th></tr>\n", .{});
    for (data, 1..) |row, i| {
        try w.print("<tr><td style=\"font-weight: bold;\">{d}</td>", .{i});
        for (row) |v| try w.print("<td>{d}</td>", .{v});
        try w.print("</tr>\n", .{});
    }
    try w.print("</table>\n", .{});
    try w.flush();
}
