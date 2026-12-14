// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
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

        pub fn show(this: *const This, w: anytype) !void {
            var p = this.head;
            while (p) |node| : (p = node.next) {
                try w.print("{d}{s}", .{ node.value, if (node.next != null) " -> " else "\n" });
            }
        }
    };
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var list = LinkedList(i32).init();
    try list.add(1);
    try list.add(2);
    try list.add(3);
    try list.show(w);
    list.head.?.next.?.value = 20; // the data member is mutable
    try list.show(w);
    list.head.?.next = list.head.?.next.?.next; // so is the link: unlink the middle element
    try list.show(w);
    try w.flush();
}
