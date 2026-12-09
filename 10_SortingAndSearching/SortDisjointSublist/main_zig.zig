// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn sortDisjoint(values: []i32, indices: []usize) void {
    std.mem.sort(usize, indices, {}, std.sort.asc(usize));
    var tmp: [16]i32 = undefined;
    for (indices, 0..) |ix, k| tmp[k] = values[ix];
    std.mem.sort(i32, tmp[0..indices.len], {}, std.sort.asc(i32));
    for (indices, 0..) |ix, k| values[ix] = tmp[k];
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var values = [_]i32{ 7, 6, 5, 4, 3, 2, 1, 0 };
    var indices = [_]usize{ 6, 1, 7 };
    sortDisjoint(&values, &indices);

    try w.writeAll("[");
    for (values, 0..) |v, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("]\n");
    try w.flush();
}
