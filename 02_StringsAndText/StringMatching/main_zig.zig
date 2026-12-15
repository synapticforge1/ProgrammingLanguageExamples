// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn tf(b: bool) []const u8 {
    return if (b) "True" else "False";
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const s1 = "abracadabra";
    const s2 = "abra";
    try w.print("{s} begins with {s}: {s}\n", .{ s1, s2, tf(std.mem.startsWith(u8, s1, s2)) });
    try w.print("{s} ends with {s}: {s}\n", .{ s1, s2, tf(std.mem.endsWith(u8, s1, s2)) });
    if (std.mem.indexOf(u8, s1, s2) != null) {
        try w.print("{s} contains {s} at these indices: ", .{ s1, s2 });
        var first = true;
        var pos: usize = 0;
        while (std.mem.indexOfPos(u8, s1, pos, s2)) |i| {
            if (!first) try w.writeAll(", ");
            try w.print("{d}", .{i});
            first = false;
            pos = i + 1;
        }
        try w.writeAll("\n");
    } else {
        try w.print("{s} does not contain {s}.\n", .{ s1, s2 });
    }
    try w.flush();
}
