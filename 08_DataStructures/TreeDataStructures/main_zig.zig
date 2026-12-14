// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (unmanaged ArrayList, std.Io) and the shared test data. See ATTRIBUTION.md.
const std = @import("std");
const ArrayList = std.ArrayList;
const Allocator = std.mem.Allocator;

pub const NestTree = struct {
    name: []const u8,
    children: ArrayList(NestTree),
    allocator: Allocator,

    pub fn init(allocator: Allocator, name: []const u8) !NestTree {
        const owned_name = try allocator.dupe(u8, name);
        return NestTree{
            .name = owned_name,
            .children = .empty,
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *NestTree) void {
        for (self.children.items) |*child| {
            child.deinit();
        }
        self.children.deinit(self.allocator);
        self.allocator.free(self.name);
    }

    pub fn addChild(self: *NestTree, name: []const u8) !void {
        const child = try NestTree.init(self.allocator, name);
        try self.children.append(self.allocator, child);
    }

    pub fn getChildMut(self: *NestTree, index: usize) ?*NestTree {
        if (index >= self.children.items.len) return null;
        return &self.children.items[index];
    }

    pub fn getName(self: *const NestTree) []const u8 {
        return self.name;
    }

    pub fn getChildren(self: *const NestTree) []const NestTree {
        return self.children.items;
    }

    pub fn equals(self: *const NestTree, other: *const NestTree) bool {
        if (!std.mem.eql(u8, self.name, other.name)) return false;
        if (self.children.items.len != other.children.items.len) return false;

        for (self.children.items, other.children.items) |*child1, *child2| {
            if (!child1.equals(child2)) return false;
        }

        return true;
    }

    // Python repr of the nest form: ('name', [child, ...])
    pub fn repr(self: *const NestTree, a: Allocator) Allocator.Error![]u8 {
        const list = try reprList(self.children.items, a);
        return std.fmt.allocPrint(a, "('{s}', {s})", .{ self.name, list });
    }

    // pprint with width 25: break what does not fit
    pub fn pprint(self: *const NestTree, a: Allocator, indent: usize, allow: usize) Allocator.Error![]u8 {
        const r = try self.repr(a);
        if (r.len + indent + allow <= 25) return r;
        const pad = try spaces(a, indent + 1);
        const list = try pprintList(self.children.items, a, indent + 1, allow + 1);
        return std.fmt.allocPrint(a, "('{s}',\n{s}{s})", .{ self.name, pad, list });
    }
};

fn spaces(a: Allocator, n: usize) ![]u8 {
    const s = try a.alloc(u8, n);
    @memset(s, ' ');
    return s;
}

fn reprList(children: []const NestTree, a: Allocator) Allocator.Error![]u8 {
    var out: ArrayList(u8) = .empty;
    try out.append(a, '[');
    for (children, 0..) |*c, i| {
        if (i > 0) try out.appendSlice(a, ", ");
        try out.appendSlice(a, try c.repr(a));
    }
    try out.append(a, ']');
    return out.items;
}

fn pprintList(children: []const NestTree, a: Allocator, indent: usize, allow: usize) Allocator.Error![]u8 {
    const r = try reprList(children, a);
    if (r.len + indent + allow <= 25) return r;
    const sep = try std.fmt.allocPrint(a, ",\n{s}", .{try spaces(a, indent + 1)});
    var out: ArrayList(u8) = .empty;
    try out.append(a, '[');
    for (children, 0..) |*c, i| {
        if (i > 0) try out.appendSlice(a, sep);
        const last = i == children.len - 1;
        try out.appendSlice(a, try c.pprint(a, indent + 1, if (last) allow + 1 else 1));
    }
    try out.append(a, ']');
    return out.items;
}

pub const IndentTree = struct {
    items: ArrayList(IndentItem),
    allocator: Allocator,

    const IndentItem = struct {
        level: i32,
        name: []const u8,
    };

    pub fn init(allocator: Allocator, nest: *const NestTree) !IndentTree {
        var items: ArrayList(IndentItem) = .empty;
        const root_name = try allocator.dupe(u8, nest.getName());
        try items.append(allocator, IndentItem{ .level = 0, .name = root_name });

        var indent_tree = IndentTree{
            .items = items,
            .allocator = allocator,
        };

        try indent_tree.fromNest(nest, 0);
        return indent_tree;
    }

    pub fn deinit(self: *IndentTree) void {
        for (self.items.items) |item| {
            self.allocator.free(item.name);
        }
        self.items.deinit(self.allocator);
    }

    fn fromNest(self: *IndentTree, nest: *const NestTree, level: i32) !void {
        for (nest.getChildren()) |*child| {
            const child_name = try self.allocator.dupe(u8, child.getName());
            try self.items.append(self.allocator, IndentItem{ .level = level + 1, .name = child_name });
            try self.fromNest(child, level + 1);
        }
    }

    pub fn format(self: *const IndentTree, a: Allocator) ![]u8 {
        var parts: ArrayList(u8) = .empty;
        var one: ArrayList(u8) = .empty;
        try one.append(a, '[');
        try parts.append(a, '[');
        for (self.items.items, 0..) |item, i| {
            const s = try std.fmt.allocPrint(a, "({d}, '{s}')", .{ item.level, item.name });
            if (i > 0) {
                try one.appendSlice(a, ", ");
                try parts.appendSlice(a, ",\n ");
            }
            try one.appendSlice(a, s);
            try parts.appendSlice(a, s);
        }
        try one.append(a, ']');
        try parts.append(a, ']');
        return if (one.items.len <= 25) one.items else parts.items;
    }

    pub fn toNest(self: *const IndentTree) !NestTree {
        if (self.items.items.len == 0) return error.EmptyIndentTree;

        var nest = try NestTree.init(self.allocator, self.items.items[0].name);
        _ = try self.toNestRecursive(&nest, 1, 0);
        return nest;
    }

    fn toNestRecursive(self: *const IndentTree, nest: *NestTree, pos: usize, level: i32) !usize {
        var current_pos = pos;

        while (current_pos < self.items.items.len and self.items.items[current_pos].level == level + 1) {
            try nest.addChild(self.items.items[current_pos].name);
            const child_index = nest.children.items.len - 1;
            if (nest.getChildMut(child_index)) |child| {
                current_pos = try self.toNestRecursive(child, current_pos + 1, level + 1);
            } else {
                current_pos += 1;
            }
        }

        return current_pos;
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const allocator = init.gpa;
    const a = init.arena.allocator();

    var n = try NestTree.init(allocator, "RosettaCode");
    defer n.deinit();

    // Add children
    try n.addChild("rocks");
    try n.addChild("mocks");

    // Access children by index to avoid borrowing issues
    if (n.getChildMut(0)) |child1| {
        try child1.addChild("code");
        try child1.addChild("comparison");
        try child1.addChild("wiki");
    }

    if (n.getChildMut(1)) |child2| {
        try child2.addChild("trolling");
    }

    try w.print("Start Nest format:\n{s}\n", .{try n.pprint(a, 0, 0)});

    var i = try IndentTree.init(allocator, &n);
    defer i.deinit();

    try w.print("\n... To Indent format:\n{s}\n", .{try i.format(a)});

    var n2 = try i.toNest();
    defer n2.deinit();

    try w.print("\n... To Nest format:\n{s}\n", .{try n2.pprint(a, 0, 0)});

    if (!n.equals(&n2)) try w.print("Whoops round-trip issues\n", .{});
    try w.flush();
}
