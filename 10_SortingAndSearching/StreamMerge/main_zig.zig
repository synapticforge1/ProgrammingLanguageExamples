// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer instead of std.debug.print, std.process.Init main, ArrayList-free allocator from init.gpa) and generalised from i32 to word slices. See ATTRIBUTION.md.
const std = @import("std");

// Generic merge function for two sorted slices
fn merge2(comptime T: type, c1: []const T, c2: []const T, action: anytype) !void {
    var idx1: usize = 0;
    var idx2: usize = 0;

    while (idx1 < c1.len and idx2 < c2.len) {
        if (std.mem.order(u8, c1[idx1], c2[idx2]) != .gt) {
            try action.call(c1[idx1]);
            idx1 += 1;
        } else {
            try action.call(c2[idx2]);
            idx2 += 1;
        }
    }

    while (idx1 < c1.len) {
        try action.call(c1[idx1]);
        idx1 += 1;
    }

    while (idx2 < c2.len) {
        try action.call(c2[idx2]);
        idx2 += 1;
    }
}

// Generic merge function for n sorted slices
fn mergeN(comptime T: type, action: anytype, all: []const []const T, allocator: std.mem.Allocator) !void {
    // Create iterator tracking (current_index, end_index) for each slice
    var vit = try allocator.alloc(struct { start: usize, end: usize }, all.len);
    defer allocator.free(vit);

    // Initialize iterators
    for (all, 0..) |slice, i| {
        vit[i] = .{ .start = 0, .end = slice.len };
    }

    while (true) {
        var done = true;
        var least: ?usize = null;

        // Find the slice with the smallest current element
        for (vit, 0..) |*iter, i| {
            if (iter.start < iter.end) {
                if (least == null) {
                    least = i;
                } else if (least) |l| {
                    if (std.mem.order(u8, all[i][iter.start], all[l][vit[l].start]) == .lt) {
                        least = i;
                    }
                }
            }
        }

        if (least) |l| {
            if (vit[l].start < vit[l].end) {
                done = false;
                try action.call(all[l][vit[l].start]);
                vit[l].start += 1;
            }
        }

        if (done) {
            break;
        }
    }
}

const Display = struct {
    w: *std.Io.Writer,
    fn call(self: Display, word: []const u8) !void {
        try self.w.print("{s}\n", .{word});
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const display: Display = .{ .w = &fw.interface };
    const allocator = init.gpa;

    const v1 = [_][]const u8{ "ant", "cat", "emu", "hen" };
    const v2 = [_][]const u8{ "bee", "cat", "dog", "hen", "owl" };
    const v3 = [_][]const u8{ "ape", "bat", "dog", "fox", "yak" };

    try mergeN([]const u8, display, &[_][]const []const u8{ &v1, &v2, &v3 }, allocator);
    try fw.interface.flush();
}
