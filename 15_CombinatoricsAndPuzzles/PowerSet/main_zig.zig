// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const s = [_]i32{ 0, 1, 2, 3 };

// A subset is a bit mask over s; bit k set means s[k] is in the subset.
fn repr(w: *std.Io.Writer, r: []const u32) !void {
    try w.writeAll("[");
    for (r, 0..) |m, i| {
        if (i > 0) try w.writeAll(", ");
        try w.writeAll("[");
        var first = true;
        for (s, 0..) |v, k| {
            if ((m >> @intCast(k)) & 1 == 1) {
                if (!first) try w.writeAll(", ");
                try w.print("{d}", .{v});
                first = false;
            }
        }
        try w.writeAll("]");
    }
    try w.writeAll("]");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var r: [1 << s.len]u32 = undefined;
    r[0] = 0;
    var n: usize = 1;
    for (s, 0..) |e, k| {
        var tmp: [1024]u8 = undefined;
        var sw = std.Io.Writer.fixed(&tmp);
        try repr(&sw, r[0..n]);
        const text = sw.buffered();
        try w.print("r: {s}", .{text});
        var pad: usize = 55;
        pad -|= text.len;
        while (pad > 0) : (pad -= 1) try w.writeAll(" ");
        try w.print(" e: {d}\n", .{e});
        for (0..n) |j| r[n + j] = r[j] | (@as(u32, 1) << @intCast(k));
        n *= 2;
    }
    try w.writeAll("\npowersetlist([0, 1, 2, 3]) =\n  ");
    try repr(w, r[0..n]);
    try w.writeAll("\n");
    try w.flush();
}
