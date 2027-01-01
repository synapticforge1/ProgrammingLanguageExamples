// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
const std = @import("std");

fn partial(n: i64, a1: i64) i64 {
    var acc: i64 = 0;
    const r1 = n - a1;
    var a2 = a1;
    while (a2 <= @divTrunc(r1, 7)) : (a2 += 1) {
        const r2 = r1 - a2;
        const x2 = a1 ^ a2;
        var a3 = a2;
        while (a3 <= @divTrunc(r2, 6)) : (a3 += 1) {
            const r3 = r2 - a3;
            const x3 = x2 ^ a3;
            var a4 = a3;
            while (a4 <= @divTrunc(r3, 5)) : (a4 += 1) {
                const r4 = r3 - a4;
                const x4 = x3 ^ a4;
                var a5 = a4;
                while (a5 <= @divTrunc(r4, 4)) : (a5 += 1) {
                    const r5 = r4 - a5;
                    const x5 = x4 ^ a5;
                    var a6 = a5;
                    while (a6 <= @divTrunc(r5, 3)) : (a6 += 1) {
                        const r6 = r5 - a6;
                        const x6 = x5 ^ a6;
                        var a7 = a6;
                        while (a7 <= @divTrunc(r6, 2)) : (a7 += 1) {
                            const a8 = r6 - a7;
                            acc += x6 ^ a7 ^ a8;
                        }
                    }
                }
            }
        }
    }
    return acc;
}

const Shared = struct {
    n: i64,
    max_a1: i64,
    next: std.atomic.Value(i64) = std.atomic.Value(i64).init(0),
    total: std.atomic.Value(i64) = std.atomic.Value(i64).init(0),
};

fn worker(s: *Shared) void {
    var sum: i64 = 0;
    while (true) {
        const a1 = s.next.fetchAdd(1, .monotonic) + 1;
        if (a1 > s.max_a1) break;
        sum += partial(s.n, a1);
    }
    _ = s.total.fetchAdd(sum, .monotonic);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const nt = @max(1, std.Thread.getCpuCount() catch 1);
    const threads = try init.gpa.alloc(std.Thread, nt);
    defer init.gpa.free(threads);
    for ([_]i64{ 100, 160, 300, 400, 500, 600 }) |n| {
        const t1 = std.Io.Timestamp.now(init.io, .awake);
        var s = Shared{ .n = n, .max_a1 = @divTrunc(n, 8) };
        for (threads) |*t| t.* = try std.Thread.spawn(.{}, worker, .{&s});
        for (threads) |t| t.join();
        try w.print("n = {d}, ans = {d}\n", .{ n, s.total.load(.monotonic) });
        try w.flush();
        const secs = @as(f64, @floatFromInt(t1.durationTo(std.Io.Timestamp.now(init.io, .awake)).nanoseconds)) / 1e9;
        std.debug.print("n = {d}, cost = {d:.6}s\n", .{ n, secs });
    }
}
