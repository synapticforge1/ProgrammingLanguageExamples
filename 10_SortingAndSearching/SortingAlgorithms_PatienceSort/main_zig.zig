// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), rewritten for the Zig 0.17 API (unmanaged ArrayList/PriorityQueue, Io-based stdout); the RC program also printed its result unsorted. See ATTRIBUTION.md.
const std = @import("std");
const Allocator = std.mem.Allocator;
const ArrayList = std.ArrayList;
const PriorityQueue = std.PriorityQueue;

// Pile structure to represent a stack of items
fn Pile(comptime T: type) type {
    return struct {
        values: ArrayList(T),

        const Self = @This();

        fn init() Self {
            return Self{ .values = .empty };
        }

        fn deinit(self: *Self, allocator: Allocator) void {
            self.values.deinit(allocator);
        }

        fn push(self: *Self, allocator: Allocator, value: T) !void {
            try self.values.append(allocator, value);
        }

        fn pop(self: *Self) ?T {
            return self.values.pop();
        }

        fn top(self: *const Self) ?T {
            if (self.values.items.len == 0) return null;
            return self.values.items[self.values.items.len - 1];
        }

        fn isEmpty(self: *const Self) bool {
            return self.values.items.len == 0;
        }
    };
}

// Compare function for priority queue (min-heap on the pile tops)
fn pileOrder(comptime T: type) type {
    return struct {
        pub fn compare(context: void, a: *Pile(T), b: *Pile(T)) std.math.Order {
            _ = context;
            const a_top = a.top() orelse return .gt;
            const b_top = b.top() orelse return .lt;
            return std.math.order(a_top, b_top);
        }
    };
}

// Patience sort implementation
fn patienceSort(comptime T: type, allocator: Allocator, slice: []T) !void {
    const PileT = Pile(T);
    var piles: ArrayList(*PileT) = .empty;
    defer {
        // Clean up all piles regardless of how we exit the function
        for (piles.items) |pile| {
            pile.deinit(allocator);
            allocator.destroy(pile);
        }
        piles.deinit(allocator);
    }

    // Sort into piles
    for (slice) |item| {
        // Try to find an existing pile to add to
        var added = false;
        for (piles.items) |pile| {
            if (pile.top()) |top| {
                if (top >= item) {
                    try pile.push(allocator, item);
                    added = true;
                    break;
                }
            }
        }

        // If no suitable pile found, create a new one
        if (!added) {
            const new_pile = try allocator.create(PileT);
            new_pile.* = PileT.init();
            try new_pile.push(allocator, item);
            try piles.append(allocator, new_pile);
        }
    }

    // Create a priority queue for efficient merging
    var queue: PriorityQueue(*PileT, void, pileOrder(T).compare) = .empty;
    defer queue.deinit(allocator);

    // Add all piles to the priority queue
    for (piles.items) |pile| {
        try queue.push(allocator, pile);
    }

    // Merge piles back into the original slice
    var i: usize = 0;
    while (queue.pop()) |smallest_pile| {
        if (smallest_pile.pop()) |value| {
            slice[i] = value;
            i += 1;

            if (!smallest_pile.isEmpty()) {
                try queue.push(allocator, smallest_pile);
            }
        }
    }

    std.debug.assert(i == slice.len);
}

fn show(w: anytype, a: []const i32) !void {
    for (a, 0..) |v, i| try w.print("{s}{d}", .{ if (i == 0) "" else " ", v });
    try w.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const allocator = init.gpa;

    var a = [_]i32{ 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
    try show(w, &a);
    try patienceSort(i32, allocator, &a);
    try show(w, &a);
    try w.flush();
}
