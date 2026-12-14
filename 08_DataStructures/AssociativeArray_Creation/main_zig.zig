// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer, unmanaged hash map). See ATTRIBUTION.md.
const std = @import("std");

const Triple = struct { gold: u32, silver: u32, bronze: u32 };

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const allocator = init.gpa;

    // The RC solution uses a string-keyed hash map; the array form keeps insertion order.
    var olympic_medals: std.StringArrayHashMapUnmanaged(Triple) = .empty;
    defer olympic_medals.deinit(allocator);

    try olympic_medals.put(allocator, "United States", .{ .gold = 1072, .silver = 859, .bronze = 749 });
    try olympic_medals.put(allocator, "Soviet Union", .{ .gold = 473, .silver = 376, .bronze = 355 });
    try olympic_medals.put(allocator, "Great Britain", .{ .gold = 246, .silver = 276, .bronze = 284 });
    try olympic_medals.put(allocator, "Germany", .{ .gold = 252, .silver = 260, .bronze = 270 });

    for (olympic_medals.keys(), olympic_medals.values()) |country, t| {
        try w.print("{s}: Triple(gold={d}, silver={d}, bronze={d})\n", .{ country, t.gold, t.silver, t.bronze });
    }
    try w.flush();
}
