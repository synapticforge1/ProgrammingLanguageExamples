// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const text = std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/input.txt", gpa, .unlimited) catch {
        try w.writeAll("File 'input.txt' not found.\n");
        try w.flush();
        return;
    };
    defer gpa.free(text);

    // lines as Python's readlines() counts them: empty lines count, a final newline adds none
    var count: usize = 0;
    var line7: []const u8 = "";
    var it = std.mem.splitScalar(u8, text, '\n');
    while (it.next()) |line| {
        if (it.peek() == null and line.len == 0) break;
        count += 1;
        if (count == 7) line7 = std.mem.trim(u8, line, " \t\r");
    }

    if (count < 7) {
        try w.print("There are only {d} lines in the file\n", .{count});
    } else if (line7.len == 0) {
        try w.writeAll("The seventh line is empty\n");
    } else {
        try w.print("The seventh line is : {s}\n", .{line7});
    }
    try w.flush();
}
