// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Node = struct {
    value: i32 = 0,
    kids: []const Node = &.{}, // empty for a leaf
};

fn l(v: i32) Node {
    return .{ .value = v };
}

fn t(comptime kids: []const Node) Node {
    return .{ .kids = kids };
}

const trees = [_]Node{
    t(&.{ l(1), l(2), l(3), l(4), l(5), l(6), l(7), l(8) }),
    t(&.{ l(1), t(&.{ t(&.{ l(2), l(3) }), t(&.{ l(4), t(&.{ l(5), t(&.{ t(&.{ l(6), l(7) }), l(8) }) }) }) }) }),
    t(&.{ t(&.{ t(&.{ t(&.{ l(1), l(2) }), l(3) }), l(4) }), l(5), l(6), l(7), l(8) }),
};

fn flat(w: *std.Io.Writer, n: Node) !void {
    if (n.kids.len == 0) return w.print("{d}", .{n.value});
    try w.writeAll("(");
    for (n.kids, 0..) |k, i| {
        if (i > 0) try w.writeAll(", ");
        try flat(w, k);
    }
    try w.writeAll(")");
}

// A tuple prints "(", its elements one per line at one column further in, and ")".
fn pprint(w: *std.Io.Writer, n: Node, indent: usize) !void {
    if (n.kids.len == 0) return w.print("{d}", .{n.value});
    try w.writeAll("(");
    for (n.kids, 0..) |k, i| {
        if (i > 0) {
            try w.writeAll(",\n");
            try w.splatByteAll(' ', indent + 1);
        }
        try pprint(w, k, indent + 1);
    }
    try w.writeAll(")");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    for (trees) |tree| {
        try w.writeAll("\nTree ");
        try flat(w, tree);
        try w.writeAll(" can be pprint'd as:\n");
        try pprint(w, tree, 0);
        try w.writeAll("\n");
    }
    try w.flush();
}
