// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no list comprehensions: Triples1 is nested loops appending to an ArrayList, Triples2 passes a callback
// (a bind), and Triples3 builds every ordered candidate and then filters.
const std = @import("std");

const Triple = struct { x: u32, y: u32, z: u32 };
const List = std.ArrayList(Triple);

fn emitTo(list: *List, gpa: std.mem.Allocator, x: u32, y: u32, z: u32) !void {
    try list.append(gpa, .{ .x = x, .y = y, .z = z });
}

fn bindTriples(n: u32, ctx: anytype, comptime emit: anytype) !void {
    var x: u32 = 1;
    while (x <= n) : (x += 1) {
        var y: u32 = x;
        while (y <= n) : (y += 1) {
            var z: u32 = y;
            while (z <= n) : (z += 1) {
                if (x * x + y * y == z * z) try emit(ctx, x, y, z);
            }
        }
    }
}

const Ctx = struct {
    list: *List,
    gpa: std.mem.Allocator,
};
fn collect(ctx: Ctx, x: u32, y: u32, z: u32) !void {
    try emitTo(ctx.list, ctx.gpa, x, y, z);
}

fn show(w: *std.Io.Writer, label: []const u8, ts: []const Triple) !void {
    try w.print("{s}: [", .{label});
    for (ts, 0..) |t, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("({d}, {d}, {d})", .{ t.x, t.y, t.z });
    }
    try w.writeAll("]\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;
    const n: u32 = 20;

    var t1: List = .empty;
    defer t1.deinit(gpa);
    var x: u32 = 1;
    while (x <= n) : (x += 1) {
        var y: u32 = x;
        while (y <= n) : (y += 1) {
            var z: u32 = y;
            while (z <= n) : (z += 1) {
                if (x * x + y * y == z * z) try emitTo(&t1, gpa, x, y, z);
            }
        }
    }
    try show(w, "Triples1", t1.items);

    var t2: List = .empty;
    defer t2.deinit(gpa);
    try bindTriples(n, Ctx{ .list = &t2, .gpa = gpa }, collect);
    try show(w, "Triples2", t2.items);

    var all: List = .empty;
    defer all.deinit(gpa);
    var a: u32 = 1;
    while (a <= n) : (a += 1) {
        var b: u32 = 1;
        while (b <= n) : (b += 1) {
            var c: u32 = 1;
            while (c <= n) : (c += 1) try emitTo(&all, gpa, a, b, c);
        }
    }
    var t3: List = .empty;
    defer t3.deinit(gpa);
    for (all.items) |t| {
        if (t.x * t.x + t.y * t.y == t.z * t.z and t.x <= t.y and t.y <= t.z) try t3.append(gpa, t);
    }
    try show(w, "Triples3", t3.items);
    try w.flush();
}
