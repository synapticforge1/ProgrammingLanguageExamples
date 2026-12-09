// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const reps = 10000;
var sink: i64 = 0;

fn nothing() void {}

fn identity(x: i32) i32 {
    return x;
}

// qsort of the list l into out (same length), as in main_py.py
fn qsort(l: []const i32, out: []i32) void {
    if (l.len <= 1) {
        for (l, 0..) |v, i| out[i] = v;
        return;
    }
    var lt: [16]i32 = undefined;
    var ge: [16]i32 = undefined;
    var nl: usize = 0;
    var ng: usize = 0;
    for (l[1..]) |y| {
        if (y < l[0]) {
            lt[nl] = y;
            nl += 1;
        } else {
            ge[ng] = y;
            ng += 1;
        }
    }
    qsort(lt[0..nl], out[0..nl]);
    out[nl] = l[0];
    qsort(ge[0..ng], out[nl + 1 ..]);
}

fn range(buf: []i32, n: usize) []i32 {
    for (0..n) |i| buf[i] = @intCast(i);
    return buf[0..n];
}

fn nowNs(io: std.Io) i96 {
    return std.Io.Clock.awake.now(io).nanoseconds;
}

fn perCallUs(io: std.Io, start: i96) f64 {
    return @as(f64, @floatFromInt(nowNs(io) - start)) / 1000.0 / reps;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;

    try w.print("nothing() -> none\n", .{});
    try w.flush();
    var t = nowNs(io);
    for (0..reps) |_| nothing();
    std.debug.print("nothing() takes {d:.4} microseconds per call\n", .{perCallUs(io, t)});

    try w.print("identity(1) -> {d}\n", .{identity(1)});
    try w.flush();
    t = nowNs(io);
    for (0..reps) |_| sink += identity(@intCast(sink & 1));
    std.debug.print("identity(1) takes {d:.4} microseconds per call\n", .{perCallUs(io, t)});

    const p: i64 = @intFromFloat(std.math.pow(f64, 2.0, 30.0));
    try w.print("pow(2, 30) -> {d}\n", .{p});
    try w.flush();
    t = nowNs(io);
    for (0..reps) |_| sink += @intFromFloat(std.math.pow(f64, 2.0, @floatFromInt(30 + (sink & 0))));
    std.debug.print("pow(2, 30) takes {d:.4} microseconds per call\n", .{perCallUs(io, t)});

    for (0..10) |n| {
        var inb: [16]i32 = undefined;
        var outb: [16]i32 = undefined;
        const l = range(&inb, n);
        qsort(l, outb[0..n]);
        try w.print("qsort(range({d})) -> [", .{n});
        for (outb[0..n], 0..) |v, i| {
            if (i > 0) try w.print(", ", .{});
            try w.print("{d}", .{v});
        }
        try w.print("]\n", .{});
        try w.flush();
        t = nowNs(io);
        for (0..reps) |_| {
            qsort(l, outb[0..n]);
            sink += if (n > 0) outb[n - 1] else 0;
        }
        std.debug.print("qsort(range({d})) takes {d:.4} microseconds per call\n", .{ n, perCallUs(io, t) });
    }
}
