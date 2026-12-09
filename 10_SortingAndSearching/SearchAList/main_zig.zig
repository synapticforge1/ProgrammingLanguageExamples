// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const haystack = [_][]const u8{ "Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo" };
    const needles = [_][]const u8{ "Washington", "Bush" };
    for (needles) |needle| {
        var idx: ?usize = null;
        for (haystack, 0..) |s, i| {
            if (std.mem.eql(u8, s, needle)) {
                idx = i;
                break;
            }
        }
        if (idx) |i| {
            try w.print("{d} {s}\n", .{ i, needle });
        } else {
            try w.print("{s} is not in haystack\n", .{needle});
        }
    }
    try w.flush();
}
