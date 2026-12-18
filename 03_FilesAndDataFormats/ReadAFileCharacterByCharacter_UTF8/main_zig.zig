// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;
    var out_buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &out_buf);
    const w = &fw.interface;

    const data = std.Io.Dir.cwd().readFileAlloc(io, "rsc/input.txt", gpa, .limited(16 * 1024 * 1024)) catch |err| {
        try w.print("An error occurred: {s}\n", .{@errorName(err)});
        try w.flush();
        return;
    };
    defer gpa.free(data);

    // One UTF-8 character (code point) at a time.
    var it = (try std.unicode.Utf8View.init(data)).iterator();
    while (it.nextCodepointSlice()) |ch| {
        try w.print("{s}\n", .{ch});
    }
    try w.flush();
}
