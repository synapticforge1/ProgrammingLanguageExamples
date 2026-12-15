// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const file_text = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/Traceback.txt", gpa, .unlimited);
    defer gpa.free(file_text);
    const raw_text = try std.mem.replaceOwned(u8, gpa, file_text, "\r\n", "\n");
    defer gpa.free(raw_text);

    var paragraphs = std.mem.splitSequence(u8, raw_text, "\n\n");
    while (paragraphs.next()) |p| {
        if (std.mem.indexOf(u8, p, "SystemError") != null) {
            if (std.mem.indexOf(u8, p, "Traceback (most recent call last):")) |index| {
                try w.print("{s}\n", .{p[index..]});
                try w.writeAll("----------------\n");
            }
        }
    }
    try w.flush();
}
