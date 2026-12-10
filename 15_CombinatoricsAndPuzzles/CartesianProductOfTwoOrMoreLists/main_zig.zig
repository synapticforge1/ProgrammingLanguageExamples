// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const List = []const i32;

fn cartesianProduct(a: std.mem.Allocator, lists: []const List) !std.ArrayList([]i32) {
    var res: std.ArrayList([]i32) = .empty;
    if (lists.len == 0) return res;
    for (lists[0]) |i| {
        const t = try a.alloc(i32, 1);
        t[0] = i;
        try res.append(a, t);
    }
    for (lists[1..]) |l| {
        var tmp: std.ArrayList([]i32) = .empty;
        for (res.items) |r| {
            for (l) |el| {
                const t = try a.alloc(i32, r.len + 1);
                @memcpy(t[0..r.len], r);
                t[r.len] = el;
                try tmp.append(a, t);
            }
        }
        res = tmp;
    }
    return res;
}

fn printList(w: *std.Io.Writer, l: []const i32) !void {
    try w.writeAll("[");
    for (l, 0..) |v, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("]");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const a = init.arena.allocator();

    const cases = [_][]const List{
        &.{ &.{ 1, 2 }, &.{ 3, 4 } },
        &.{ &.{ 3, 4 }, &.{ 1, 2 } },
        &.{ &.{ 1, 2 }, &.{} },
        &.{ &.{}, &.{ 1, 2 } },
        &.{ &.{ 1776, 1789 }, &.{ 7, 12 }, &.{ 4, 14, 23 }, &.{ 0, 1 } },
        &.{ &.{ 1, 2, 3 }, &.{30}, &.{ 500, 100 } },
        &.{ &.{ 1, 2, 3 }, &.{}, &.{ 500, 100 } },
    };
    for (cases) |c| {
        for (c, 0..) |l, i| {
            if (i > 0) try w.writeAll(" x ");
            try printList(w, l);
        }
        try w.writeAll("\n[");
        const res = try cartesianProduct(a, c);
        for (res.items, 0..) |t, i| {
            if (i > 0) try w.writeAll(", ");
            try printList(w, t);
        }
        try w.writeAll("]\n\n");
    }
    try w.flush();
}
