// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/input.txt", init.gpa, .unlimited);
    defer init.gpa.free(text);

    // split at every newline, but skip the empty piece after a final newline
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |line| {
        if (lines.peek() == null and line.len == 0) break;
        try w.print("{s}\n", .{std.mem.trim(u8, line, " \t\r\n")});
    }
    try w.flush();
}
