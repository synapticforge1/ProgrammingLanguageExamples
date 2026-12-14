// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.PriorityQueue, std.Io writer, array lists). See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
const std = @import("std");

const Node = struct {
    frequency: usize,
    key: u8, // first symbol of the subtree: the tie-break
    kind: union(enum) {
        internal: struct {
            left: *Node,
            right: *Node,
        },
        leaf: u8,
    },

    fn initLeaf(frequency: usize, ch: u8) Node {
        return .{
            .frequency = frequency,
            .key = ch,
            .kind = .{ .leaf = ch },
        };
    }

    fn initInternal(
        allocator: std.mem.Allocator,
        left_child: Node,
        right_child: Node,
    ) !Node {
        const left = try allocator.create(Node);
        const right = try allocator.create(Node);
        left.* = left_child;
        right.* = right_child;
        return .{
            .frequency = left_child.frequency + right_child.frequency,
            .key = left_child.key,
            .kind = .{ .internal = .{ .left = left, .right = right } },
        };
    }

    fn compare(context: void, a: Node, b: Node) std.math.Order {
        _ = context;
        const by_frequency = std.math.order(a.frequency, b.frequency);
        if (by_frequency != .eq) return by_frequency;
        return std.math.order(a.key, b.key);
    }
};

const Entry = struct {
    sym: u8,
    code: []const u8,
};

fn shorterFirst(context: void, a: Entry, b: Entry) bool {
    _ = context;
    if (a.code.len != b.code.len) return a.code.len < b.code.len;
    return a.sym < b.sym;
}

pub fn main(init: std.process.Init) !void {
    const text = "this is an example for huffman encoding";

    // everything lives in the arena, which is freed at exit
    const allocator = init.arena.allocator();

    var frequencies: [256]usize = @splat(0);
    for (text) |ch| {
        frequencies[ch] += 1;
    }

    var prioritized_frequencies: std.PriorityQueue(Node, void, Node.compare) = .empty;
    for (frequencies, 0..) |freq, ch| {
        if (freq > 0) {
            try prioritized_frequencies.push(allocator, Node.initLeaf(freq, @intCast(ch)));
        }
    }

    while (prioritized_frequencies.count() > 1) {
        const left_child = prioritized_frequencies.pop().?;
        const right_child = prioritized_frequencies.pop().?;
        try prioritized_frequencies.push(allocator, try Node.initInternal(allocator, left_child, right_child));
    }

    const root = prioritized_frequencies.peek().?;

    var codes: std.ArrayList(Entry) = .empty;
    try generateCodes(allocator, &root, &.{}, &codes);

    // shortest code first, then by symbol
    std.mem.sort(Entry, codes.items, {}, shorterFirst);

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const stdout = &fw.interface;
    try stdout.print("Symbol\tWeight\tHuffman Code\n", .{});
    for (codes.items) |item| {
        try stdout.print("{c}\t\t{d}\t\t{s}\n", .{
            item.sym,
            frequencies[item.sym],
            item.code,
        });
    }
    try stdout.flush();
}

fn generateCodes(
    arena: std.mem.Allocator,
    node: *const Node,
    prefix: []const u8,
    out_codes: *std.ArrayList(Entry),
) !void {
    switch (node.kind) {
        .internal => |inner| {
            const left_prefix = try arena.alloc(u8, prefix.len + 1);
            @memcpy(left_prefix[0..prefix.len], prefix);
            left_prefix[prefix.len] = '0';
            try generateCodes(arena, inner.left, left_prefix, out_codes);

            const right_prefix = try arena.alloc(u8, prefix.len + 1);
            @memcpy(right_prefix[0..prefix.len], prefix);
            right_prefix[prefix.len] = '1';
            try generateCodes(arena, inner.right, right_prefix, out_codes);
        },
        .leaf => |ch| {
            try out_codes.append(arena, .{ .sym = ch, .code = prefix });
        },
    }
}
