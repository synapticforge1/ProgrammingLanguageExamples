// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 and the shared test data. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    // StringArrayHashMap iterates in insertion order.
    var hash_map: std.StringArrayHashMapUnmanaged(i32) = .empty;
    defer hash_map.deinit(init.gpa);

    try hash_map.put(init.gpa, "hello", 13);
    try hash_map.put(init.gpa, "world", 31);
    try hash_map.put(init.gpa, "!", 71);

    var iter = hash_map.iterator();
    while (iter.next()) |entry| {
        const key = entry.key_ptr.*;
        const value = entry.value_ptr.*;
        try w.print("key = {s}, value = {d}\n", .{ key, value });
    }

    for (hash_map.keys()) |key| {
        try w.print("key = {s}\n", .{key});
    }
    for (hash_map.keys()) |key| {
        try w.print("key = {s}\n", .{key});
    }

    for (hash_map.values()) |value| {
        try w.print("value = {d}\n", .{value});
    }
    try w.flush();
}
