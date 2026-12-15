// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn multisplit(w: *std.Io.Writer, text: []const u8, sep: []const []const u8) !void {
    var lastmatch: usize = 0;
    var i: usize = 0;
    var first = true;
    try w.writeAll("[");
    while (i < text.len) {
        var matched = false;
        for (sep, 0..) |s, j| {
            if (std.mem.startsWith(u8, text[i..], s)) {
                if (i > lastmatch) {
                    if (!first) try w.writeAll(", ");
                    first = false;
                    try w.print("'{s}'", .{text[lastmatch..i]});
                }
                if (!first) try w.writeAll(", ");
                first = false;
                try w.print("({d}, {d})", .{ j, i });
                i += s.len;
                lastmatch = i;
                matched = true;
                break;
            }
        }
        if (!matched) i += 1;
    }
    if (i > lastmatch) {
        if (!first) try w.writeAll(", ");
        try w.print("'{s}'", .{text[lastmatch..i]});
    }
    try w.writeAll("]\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try multisplit(w, "a!===b=!=c", &.{ "==", "!=", "=" });
    try multisplit(w, "a!===b=!=c", &.{ "!=", "==", "=" });
    try w.flush();
}
