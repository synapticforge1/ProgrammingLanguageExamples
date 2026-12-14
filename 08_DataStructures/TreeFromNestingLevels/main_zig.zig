// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().
const std = @import("std");

const Node = union(enum) {
    leaf: i32,
    list: std.ArrayList(Node),
};

const Result = struct { index: usize, node: Node };

// Python's to_tree: returns the index reached and the list built.
fn toTree(a: std.mem.Allocator, x: []const i32, start: usize, depth: i32) !Result {
    var index = start;
    var so_far: std.ArrayList(Node) = .empty;
    while (index < x.len) {
        const this = x[index];
        if (this == depth) {
            try so_far.append(a, .{ .leaf = this });
        } else if (this > depth) {
            const r = try toTree(a, x, index, depth + 1);
            index = r.index;
            try so_far.append(a, r.node);
        } else {
            index -= 1;
            break;
        }
        index += 1;
    }
    return .{ .index = index, .node = .{ .list = so_far } };
}

fn repr(a: std.mem.Allocator, n: Node, out: *std.ArrayList(u8)) !void {
    switch (n) {
        .leaf => |v| try out.appendSlice(a, try std.fmt.allocPrint(a, "{d}", .{v})),
        .list => |items| {
            try out.append(a, '[');
            for (items.items, 0..) |e, i| {
                if (i > 0) try out.appendSlice(a, ", ");
                try repr(a, e, out);
            }
            try out.append(a, ']');
        },
    }
}

// pprint's _format with width 9
fn format(a: std.mem.Allocator, n: Node, indent: usize, allow: usize, out: *std.ArrayList(u8)) !void {
    var one: std.ArrayList(u8) = .empty;
    try repr(a, n, &one);
    switch (n) {
        .list => |items| if (items.items.len > 0 and one.items.len + indent + allow > 9) {
            try out.append(a, '[');
            for (items.items, 0..) |e, i| {
                if (i > 0) {
                    try out.appendSlice(a, ",\n");
                    try out.appendNTimes(a, ' ', indent + 1);
                }
                const al: usize = if (i == items.items.len - 1) allow + 1 else 1;
                try format(a, e, indent + 1, al, out);
            }
            try out.append(a, ']');
            return;
        },
        else => {},
    }
    try out.appendSlice(a, one.items);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const a = init.arena.allocator();

    const exercises = [_][]const i32{
        &.{},
        &.{ 1, 2, 4 },
        &.{ 3, 1, 3, 1 },
        &.{ 1, 2, 3, 1 },
        &.{ 3, 2, 1, 3 },
        &.{ 3, 3, 3, 1, 1, 3, 3, 3 },
    };
    for (exercises) |flat| {
        var flat_list: std.ArrayList(Node) = .empty;
        for (flat) |v| try flat_list.append(a, .{ .leaf = v });
        const nest = (try toTree(a, flat, 0, 1)).node;
        var s1: std.ArrayList(u8) = .empty;
        try repr(a, .{ .list = flat_list }, &s1);
        var s2: std.ArrayList(u8) = .empty;
        try repr(a, nest, &s2);
        try w.print("{s} NESTS TO: {s}\n", .{ s1.items, s2.items });
        var text: std.ArrayList(u8) = .empty;
        try format(a, nest, 0, 0, &text);
        try w.print(" OR {s}\n\n", .{try std.mem.replaceOwned(u8, a, text.items, "\n", "\n    ")});
    }
    try w.flush();
}
