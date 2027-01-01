// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
const std = @import("std");

fn fibonacciSearch(lys: []const i64, val: i64) ?usize {
    const n: i64 = @intCast(lys.len);
    var fib_m_minus_2: i64 = 0;
    var fib_m_minus_1: i64 = 1;
    var fib_m = fib_m_minus_1 + fib_m_minus_2;
    while (fib_m < n) {
        fib_m_minus_2 = fib_m_minus_1;
        fib_m_minus_1 = fib_m;
        fib_m = fib_m_minus_1 + fib_m_minus_2;
    }
    var index: i64 = -1;
    while (fib_m > 1) {
        const i = @min(index + fib_m_minus_2, n - 1);
        const item = lys[@intCast(i)];
        if (item < val) {
            fib_m = fib_m_minus_1;
            fib_m_minus_1 = fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
            index = i;
        } else if (item > val) {
            fib_m = fib_m_minus_2;
            fib_m_minus_1 = fib_m_minus_1 - fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
        } else {
            return @intCast(i);
        }
    }
    const next: usize = @intCast(index + 1);
    if (fib_m_minus_1 != 0 and index < n - 1 and lys[next] == val) return next;
    return null;
}

fn show(w: *std.Io.Writer, lys: []const i64, val: i64) !void {
    if (fibonacciSearch(lys, val)) |index| {
        try w.print("{d}: index {d}\n", .{ val, index });
    } else {
        try w.print("{d}: not in the list\n", .{val});
    }
}

fn printList(w: *std.Io.Writer, lys: []const i64) !void {
    try w.writeAll("[");
    for (lys, 0..) |v, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("]\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const numbers = [_]i64{ 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 };
    try printList(w, &numbers);
    for ([_]i64{ 6, 1, 11, 0, 12 }) |val| try show(w, &numbers, val);

    const primes = [_]i64{ 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
    try printList(w, &primes);
    for ([_]i64{ 2, 3, 13, 29, 31, 1, 12, 40 }) |val| try show(w, &primes, val);
    try w.flush();
}
