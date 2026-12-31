// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes (hand-written scan). Reads argv[1] or rsc/input.txt.
const std = @import("std");

fn isSpace(c: u8) bool {
    return c == ' ' or c == '\t' or c == '\n' or c == '\r' or c == 0x0b or c == 0x0c;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const infile: []const u8 = if (args.len > 1) args[1] else "rsc/input.txt";
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, infile, gpa, .unlimited);
    defer gpa.free(text);

    const key = "include(\"";
    var pos: usize = 0;
    var s: usize = 1;
    while (s <= text.len) {
        const idx = std.mem.indexOfPos(u8, text, s, key) orelse break;
        s = idx + 1;
        if (!isSpace(text[idx - 1])) continue;
        const j = idx + key.len;
        const k = std.mem.indexOfScalarPos(u8, text, j, '"') orelse break;
        if (k == j or k + 2 >= text.len or text[k + 1] != ')' or !isSpace(text[k + 2])) continue;
        try w.writeAll(text[pos..idx]);
        const content = std.Io.Dir.cwd().readFileAlloc(init.io, text[j..k], gpa, .unlimited) catch |y| {
            std.debug.print("Warning: {s}: {s}\n", .{ text[j..k], @errorName(y) });
            try w.writeAll(text[idx .. k + 3]);
            pos = k + 3;
            s = pos + 1;
            continue;
        };
        defer gpa.free(content);
        try w.writeAll(content);
        try w.writeAll(text[k + 2 .. k + 3]);
        pos = k + 3;
        s = pos + 1;
    }
    try w.writeAll(text[pos..]);
    try w.flush();
}
