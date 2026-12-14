// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// An element is either an integer or a string (the shared data mixes both).
const Item = union(enum) {
    num: i32,
    str: []const u8,

    fn eql(a: Item, b: Item) bool {
        return switch (a) {
            .num => |x| switch (b) {
                .num => |y| x == y,
                else => false,
            },
            .str => |x| switch (b) {
                .str => |y| std.mem.eql(u8, x, y),
                else => false,
            },
        };
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const items = [_]Item{
        .{ .num = 1 },  .{ .num = 2 },  .{ .num = 3 },  .{ .str = "a" },
        .{ .str = "b" }, .{ .str = "c" }, .{ .num = 2 },  .{ .num = 3 },
        .{ .num = 4 },  .{ .str = "b" }, .{ .str = "c" }, .{ .str = "d" },
    };

    var unique: [items.len]Item = undefined;
    var count: usize = 0;
    for (items) |x| {
        var seen = false;
        for (unique[0..count]) |u| {
            if (u.eql(x)) {
                seen = true;
                break;
            }
        }
        if (!seen) {
            unique[count] = x;
            count += 1;
        }
    }

    try w.writeAll("[");
    for (unique[0..count], 0..) |u, i| {
        if (i > 0) try w.writeAll(", ");
        switch (u) {
            .num => |n| try w.print("{d}", .{n}),
            .str => |s| try w.print("'{s}'", .{s}),
        }
    }
    try w.writeAll("]\n");
    try w.flush();
}
