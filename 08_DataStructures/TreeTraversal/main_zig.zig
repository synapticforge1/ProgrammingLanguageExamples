// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Node = struct {
    value: u32,
    left: ?*const Node = null,
    right: ?*const Node = null,
};

const Out = struct {
    w: *std.Io.Writer,

    fn visit(self: Out, v: u32) void {
        self.w.print("{d} ", .{v}) catch {};
    }
};

fn preorder(n: ?*const Node, out: Out) void {
    const node = n orelse return;
    out.visit(node.value);
    preorder(node.left, out);
    preorder(node.right, out);
}

fn inorder(n: ?*const Node, out: Out) void {
    const node = n orelse return;
    inorder(node.left, out);
    out.visit(node.value);
    inorder(node.right, out);
}

fn postorder(n: ?*const Node, out: Out) void {
    const node = n orelse return;
    postorder(node.left, out);
    postorder(node.right, out);
    out.visit(node.value);
}

// right, left, node
fn reversePreorder(n: ?*const Node, out: Out) void {
    const node = n orelse return;
    reversePreorder(node.right, out);
    reversePreorder(node.left, out);
    out.visit(node.value);
}

// Level order into a fixed array, using the array itself as the queue.
fn levelorder(root: *const Node, seen: *[16]*const Node) usize {
    var count: usize = 0;
    var head: usize = 0;
    seen[count] = root;
    count += 1;
    while (head < count) : (head += 1) {
        const n = seen[head];
        if (n.left) |l| {
            seen[count] = l;
            count += 1;
        }
        if (n.right) |r| {
            seen[count] = r;
            count += 1;
        }
    }
    return count;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const out = Out{ .w = w };

    const n7 = Node{ .value = 7 };
    const n8 = Node{ .value = 8 };
    const n9 = Node{ .value = 9 };
    const n5 = Node{ .value = 5 };
    const n4 = Node{ .value = 4, .left = &n7 };
    const n6 = Node{ .value = 6, .left = &n8, .right = &n9 };
    const n2 = Node{ .value = 2, .left = &n4, .right = &n5 };
    const n3 = Node{ .value = 3, .left = &n6 };
    const root = Node{ .value = 1, .left = &n2, .right = &n3 };

    var seen: [16]*const Node = undefined;

    try w.writeAll("  preorder: ");
    preorder(&root, out);
    try w.writeAll("\n   inorder: ");
    inorder(&root, out);
    try w.writeAll("\n postorder: ");
    postorder(&root, out);
    try w.writeAll("\nlevelorder: ");
    const count = levelorder(&root, &seen);
    for (seen[0..count]) |n| out.visit(n.value);
    try w.writeAll("\n\nThe generalisation of function dfs allows:\n");
    try w.writeAll("    reverse_preorder: ");
    reversePreorder(&root, out);
    try w.writeAll("\nThe generalisation of function ls allows:\n");
    try w.writeAll("     bottom_up_order: ");
    var i: usize = count;
    while (i > 0) {
        i -= 1;
        out.visit(seen[i].value);
    }
    try w.writeAll("\n");
    try w.flush();
}
