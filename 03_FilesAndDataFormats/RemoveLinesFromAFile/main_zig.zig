// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_zig/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up. Retries removal (Windows can briefly hold a deleted file).
const std = @import("std");

// Byte offset where each line starts (a line ends at '\n' or at the end of the text).
fn lineStarts(gpa: std.mem.Allocator, text: []const u8) !std.ArrayList(usize) {
    var starts: std.ArrayList(usize) = .empty;
    var pos: usize = 0;
    while (pos < text.len) {
        try starts.append(gpa, pos);
        pos = if (std.mem.indexOfScalarPos(u8, text, pos, '\n')) |nl| nl + 1 else text.len;
    }
    return starts;
}

fn removeLines(init: std.process.Init, w: *std.Io.Writer, name: []const u8, path: []const u8, start_line: usize, num_lines: usize) !void {
    const gpa = init.gpa;
    const cwd = std.Io.Dir.cwd();
    std.debug.assert(path.len > 0 and start_line >= 1 and num_lines >= 1);
    const text = cwd.readFileAlloc(init.io, path, gpa, .unlimited) catch {
        try w.print("{s} does not exist\n", .{name});
        return;
    };
    const starts = try lineStarts(gpa, text);
    const size = starts.items.len;
    if (start_line > size) {
        try w.print("The starting line is beyond the length of the file\n", .{});
        return;
    }
    var n = num_lines;
    if (start_line + num_lines - 1 > size) {
        try w.print("Attempting to remove some lines which are beyond the end of the file\n", .{});
        n = size - start_line + 1;
    }
    const a = starts.items[start_line - 1];
    const b = if (start_line + n - 1 < size) starts.items[start_line + n - 1] else text.len;
    const out = try std.mem.concat(gpa, u8, &.{ text[0..a], text[b..] });
    try cwd.writeFile(init.io, .{ .sub_path = path, .data = out });
}

fn printFile(init: std.process.Init, w: *std.Io.Writer, name: []const u8, path: []const u8, message: []const u8) !void {
    const text = std.Io.Dir.cwd().readFileAlloc(init.io, path, init.gpa, .unlimited) catch {
        try w.print("{s} does not exist\n", .{name});
        return;
    };
    try w.print("\nContents of {s} {s}:\n", .{ name, message });
    var it = std.mem.splitScalar(u8, text, '\n');
    while (it.next()) |line| {
        if (line.len == 0 and it.peek() == null) break;
        try w.print("{s}\n", .{std.mem.trim(u8, line, " \t\r")});
    }
}

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
fn removeWork(io: std.Io) !void {
    const cwd = std.Io.Dir.cwd();
    var i: usize = 0;
    while (i < 50) : (i += 1) {
        cwd.deleteTree(io, "work_zig") catch {};
        if (cwd.access(io, "work_zig", .{})) |_| {} else |_| return;
        try io.sleep(.fromMilliseconds(20), .awake);
    }
    return error.CannotRemoveWorkFolder;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();
    const path = "work_zig/input.txt";

    try removeWork(io);
    try cwd.createDirPath(io, "work_zig");
    try std.Io.Dir.copyFile(cwd, "rsc/input_original.txt", cwd, path, io, .{});

    try printFile(init, w, "input.txt", path, "before removal");
    try removeLines(init, w, "input.txt", path, 2, 3);
    try printFile(init, w, "input.txt", path, "after removal of 3 lines starting from the second");
    try w.flush();
    try removeWork(io);
}
