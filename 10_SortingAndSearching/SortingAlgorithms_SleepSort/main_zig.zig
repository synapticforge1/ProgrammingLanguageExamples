// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// One task per value: sleep value*50 ms, then append the value to the result.
const Shared = struct {
    mutex: std.Io.Mutex = .init,
    out: [64]i32 = undefined,
    n: usize = 0,
};

fn worker(io: std.Io, shared: *Shared, v: i32) std.Io.Cancelable!void {
    try io.sleep(.fromMilliseconds(@as(i64, v) * 50), .awake);
    shared.mutex.lockUncancelable(io);
    defer shared.mutex.unlock(io);
    shared.out[shared.n] = v;
    shared.n += 1;
}

fn sleepSort(io: std.Io, a: []i32) !void {
    var shared: Shared = .{};
    var group: std.Io.Group = .init;
    for (a) |v| try group.concurrent(io, worker, .{ io, &shared, v });
    try group.await(io);
    @memcpy(a, shared.out[0..a.len]);
}

fn show(w: *std.Io.Writer, a: []const i32) !void {
    for (a, 0..) |v, i| try w.print("{s}{d}", .{ if (i == 0) "" else " ", v });
    try w.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var a = [_]i32{ 3, 1, 4, 1, 5, 9, 2, 6 };
    try show(w, &a);
    try sleepSort(init.io, &a);
    try show(w, &a);
    try w.flush();
}
