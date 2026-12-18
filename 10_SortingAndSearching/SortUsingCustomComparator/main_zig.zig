// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (new std.Io writer API and std.process.Init main; std.debug.print goes to stderr). See ATTRIBUTION.md.
const std = @import("std");

/// Sort by descending length and ascending lexicographical order.
/// If true, element will remain on it's place.
fn lessThanFn(context: void, left: []const u8, right: []const u8) bool {
    _ = context;
    // Sort by descending length
    switch (std.math.order(left.len, right.len)) {
        .lt => return false,
        .eq => {},
        .gt => return true,
    }

    // If length is equal, sort by ascending lexicographical order
    return switch (std.ascii.orderIgnoreCase(left, right)) {
        .lt => true,
        .eq => false,
        .gt => false,
    };
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var words = [_][]const u8{ "Here", "are", "some", "sample", "strings", "to", "be", "sorted" };

    std.mem.sort([]const u8, &words, {}, lessThanFn);

    for (words, 0..) |word, i| {
        if (i > 0) try w.writeAll(" ");
        try w.writeAll(word);
    }
    try w.writeAll("\n");
    try w.flush();
}
