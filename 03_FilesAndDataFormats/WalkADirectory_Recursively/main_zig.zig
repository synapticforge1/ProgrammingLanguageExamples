// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn lessThan(_: void, a: []const u8, b: []const u8) bool {
    return std.mem.order(u8, a, b) == .lt;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;
    var dir = try std.Io.Dir.cwd().openDir(io, "rsc/music", .{ .iterate = true });
    defer dir.close(io);

    var found: std.ArrayList([]const u8) = .empty;
    var walker = try dir.walk(gpa);
    defer walker.deinit();
    while (try walker.next(io)) |entry| {
        if (entry.kind == .directory) continue;
        if (!std.mem.endsWith(u8, entry.basename, ".mp3")) continue;
        const rel = try gpa.dupe(u8, entry.path);
        std.mem.replaceScalar(u8, rel, '\\', '/');
        try found.append(gpa, rel);
    }
    std.mem.sort([]const u8, found.items, {}, lessThan);

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    for (found.items) |n| try w.print("{s}\n", .{n});
    try w.flush();
}
