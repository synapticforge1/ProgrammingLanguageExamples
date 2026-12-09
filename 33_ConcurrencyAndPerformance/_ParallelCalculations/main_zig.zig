// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Written for this collection from the task description (Rosetta Code has no Zig solution; the Python version's algorithm, one std.Thread per number). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const numbers = [_]u64{
    112272537195293,
    112582718962171,
    112272537095293,
    115280098190773,
    115797840077099,
    1099726829285419,
};

fn lowestFactor(n: u64, start: u64) u64 {
    if (n % 2 == 0) return 2;
    const search_max: u64 = @as(u64, @intFromFloat(@sqrt(@as(f64, @floatFromInt(n))))) + 1;
    var i = start;
    while (i < search_max) : (i += 2) {
        if (n % i == 0) return i;
    }
    return n;
}

fn worker(n: u64, out: *u64) void {
    out.* = lowestFactor(n, 3);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    // One thread per number; each writes only its own slot.
    var lowest: [numbers.len]u64 = undefined;
    var threads: [numbers.len]std.Thread = undefined;
    for (numbers, 0..) |n, i| {
        threads[i] = try std.Thread.spawn(.{}, worker, .{ n, &lowest[i] });
    }
    for (threads) |t| t.join();

    try w.print("For these numbers:\n", .{});
    for (numbers) |n| try w.print("{d}\n", .{n});

    var best: usize = 0;
    for (1..numbers.len) |i| {
        if (lowest[i] > lowest[best] or (lowest[i] == lowest[best] and numbers[i] > numbers[best])) best = i;
    }

    var n = numbers[best];
    var low = lowest[best];
    try w.print("The one with the largest minimum prime factor is {d}:\n", .{n});
    try w.print("All its prime factors in order are: [", .{});
    var first = true;
    while (n > 1) {
        if (!first) try w.print(", ", .{});
        first = false;
        try w.print("{d}", .{low});
        n /= low;
        low = lowestFactor(n, @max(low, 3));
    }
    try w.print("]\n", .{});
    try w.flush();
}
