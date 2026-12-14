// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (unmanaged containers, stdout writer, arena allocator) and the shared output. See ATTRIBUTION.md.
const std = @import("std");
const ArrayList = std.ArrayList;
const Allocator = std.mem.Allocator;

fn compress(allocator: Allocator, data: []const u8) !ArrayList(u32) {
    // Build initial dictionary
    var dictionary: std.StringHashMapUnmanaged(u32) = .empty;
    for (0..256) |i| {
        const key = try allocator.alloc(u8, 1);
        key[0] = @intCast(i);
        try dictionary.put(allocator, key, @intCast(i));
    }

    var w: ArrayList(u8) = .empty;
    var compressed: ArrayList(u32) = .empty;

    for (data) |b| {
        // wc = w + b
        var wc = try w.clone(allocator);
        try wc.append(allocator, b);

        if (dictionary.contains(wc.items)) {
            w = wc;
        } else {
            // Write w to output
            try compressed.append(allocator, dictionary.get(w.items).?);

            // wc is a new sequence; add it to the dictionary
            try dictionary.put(allocator, wc.items, @intCast(dictionary.count()));

            w = .empty;
            try w.append(allocator, b);
        }
    }

    // Write remaining output if necessary
    if (w.items.len > 0) {
        try compressed.append(allocator, dictionary.get(w.items).?);
    }

    return compressed;
}

fn decompress(allocator: Allocator, data: []const u32) !ArrayList(u8) {
    var decompressed: ArrayList(u8) = .empty;
    if (data.len == 0) return decompressed;

    // Build the dictionary
    var dictionary: ArrayList([]const u8) = .empty;
    for (0..256) |i| {
        const value = try allocator.alloc(u8, 1);
        value[0] = @intCast(i);
        try dictionary.append(allocator, value);
    }

    var w: []const u8 = dictionary.items[data[0]];
    try decompressed.appendSlice(allocator, w);

    for (data[1..]) |k| {
        var entry: []const u8 = undefined;
        if (k < dictionary.items.len) {
            entry = dictionary.items[k];
        } else if (k == dictionary.items.len) {
            // Special case: k is not in the dictionary yet
            const temp = try allocator.alloc(u8, w.len + 1);
            @memcpy(temp[0..w.len], w);
            temp[w.len] = w[0];
            entry = temp;
        } else {
            std.debug.panic("Invalid dictionary key: {}\n", .{k});
        }

        try decompressed.appendSlice(allocator, entry);

        // New sequence: w + entry[0]
        const new_sequence = try allocator.alloc(u8, w.len + 1);
        @memcpy(new_sequence[0..w.len], w);
        new_sequence[w.len] = entry[0];
        try dictionary.append(allocator, new_sequence);

        w = entry;
    }

    return decompressed;
}

pub fn main(init: std.process.Init) !void {
    // An arena owns every dictionary string, so nothing is freed one by one.
    const allocator = init.arena.allocator();

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const out = &fw.interface;

    const compressed = try compress(allocator, "TOBEORNOTTOBEORTOBEORNOT");
    try out.writeAll("[");
    for (compressed.items, 0..) |code, i| {
        if (i > 0) try out.writeAll(", ");
        try out.print("{d}", .{code});
    }
    try out.writeAll("]\n");

    const decompressed = try decompress(allocator, compressed.items);
    try out.print("{s}\n", .{decompressed.items});
    try out.flush();
}
