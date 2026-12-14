// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer). See ATTRIBUTION.md.
const std = @import("std");

var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);

const allocator = arena.allocator();

pub fn LinkedList(comptime Value: type) type {
    return struct {
        const This = @This();

        const Node = struct {
            value: Value,
            next: ?*Node,
        };

        head: ?*Node,
        tail: ?*Node,

        pub fn init() This {
            return LinkedList(Value){
                .head = null,
                .tail = null,
            };
        }

        pub fn add(this: *This, value: Value) !void {
            const newNode = try allocator.create(Node);

            newNode.* = .{ .value = value, .next = null };

            if (this.tail) |tail| {
                tail.next = newNode;
                this.tail = newNode;
            } else if (this.head) |head| {
                head.next = newNode;
                this.tail = newNode;
            } else {
                this.head = newNode;
            }
        }
    };
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var l1 = LinkedList([]const u8).init();

    try l1.add("big");
    try l1.add("fjords");
    try l1.add("vex");
    try l1.add("quick");
    try l1.add("waltz");
    try l1.add("nymph");

    var h = l1.head;

    while (h) |head| : (h = head.next) {
        try w.print("{s}{s}", .{ head.value, if (head.next != null) " -> " else "\n" });
    }
    try w.flush();
}
