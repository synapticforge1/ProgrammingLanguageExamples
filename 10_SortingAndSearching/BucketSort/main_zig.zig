// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
const std = @import("std");

fn insertionSort(bucket: []f64) void {
    if (bucket.len < 2) return;
    for (1..bucket.len) |i| {
        const value = bucket[i];
        var j = i;
        while (j > 0 and value < bucket[j - 1]) : (j -= 1) bucket[j] = bucket[j - 1];
        bucket[j] = value;
    }
}

fn bucketSort(gpa: std.mem.Allocator, input: []const f64) ![]f64 {
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    const n = input.len;
    const size = std.mem.max(f64, input) / @as(f64, @floatFromInt(n));

    // Create n empty buckets
    const buckets = try gpa.alloc(std.ArrayList(f64), n);
    @memset(buckets, .empty);

    // Put the values into the buckets based on the size
    for (input) |x| {
        const j: usize = @intFromFloat(x / size);
        try buckets[if (j != n) j else n - 1].append(gpa, x);
    }

    // Sort the values within each bucket
    for (buckets) |bucket| insertionSort(bucket.items);

    // Join the sorted buckets into a single list
    var output: std.ArrayList(f64) = .empty;
    for (buckets) |bucket| try output.appendSlice(gpa, bucket.items);
    return output.items;
}

fn show(out: *std.Io.Writer, numbers: []const f64) !void {
    try out.writeAll("[");
    for (numbers, 0..) |x, i| try out.print("{s}{d:.2}", .{ if (i == 0) "" else ", ", x });
    try out.writeAll("]\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const out = &fw.interface;
    // The arena frees the buckets and the sorted lists when the program ends
    const arena = init.arena.allocator();
    // The numbers must be 0 or more, with at least one above 0
    const lists = [_][]const f64{
        &.{ 1.20, 0.22, 0.43, 0.36, 0.39, 0.27 },
        &.{ 29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7 },
    };
    for (lists) |input| {
        try out.writeAll("ORIGINAL LIST:\n");
        try show(out, input);
        try out.writeAll("SORTED LIST:\n");
        try show(out, try bucketSort(arena, input));
    }
    try out.flush();
}
