// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn lessThan(_: void, a: []const u8, b: []const u8) bool {
    return std.mem.lessThan(u8, a, b);
}

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const alloc = init.arena.allocator();

    try w.writeAll("In lexicographical order:\n\n");
    for ([_]i32{ 0, 5, 13, 21, -22 }) |n| {
        const first: i32 = if (n < 1) n else 1;
        const last: i32 = if (n < 1) 1 else n;
        var strs: std.ArrayList([]const u8) = .empty;
        var i = first;
        while (i <= last) : (i += 1) {
            try strs.append(alloc, try std.fmt.allocPrint(alloc, "{d}", .{i}));
        }
        std.mem.sort([]const u8, strs.items, {}, lessThan);
        var nb: [16]u8 = undefined;
        const ns = try std.fmt.bufPrint(&nb, "{d}", .{n});
        try w.print("{s:>3}: [", .{ns});
        for (strs.items, 0..) |s, k| {
            if (k > 0) try w.writeAll(", ");
            try w.writeAll(s);
        }
        try w.writeAll("]\n");
    }
    try w.flush();
}
