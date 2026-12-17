// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Cell = struct { value: i32 };

fn foo(w: *std.Io.Writer, s: []const u8) !void {
    try w.print("{s}\n", .{s});
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var dcell = Cell{ .value = 10 };
    const d: *Cell = &dcell;
    try w.print("{d}\n", .{d.value});

    const b = [_]*const fn (*std.Io.Writer, []const u8) anyerror!void{&foo}; // a function pointer in an array
    try b[0](w, "foo");

    var v: i32 = 3;
    var pointer: *i32 = &v;
    try w.print("var = {d}, *pointer = {d}\n", .{ v, pointer.* });
    pointer.* = 42;
    try w.print("after *pointer = 42: var = {d}\n", .{v});
    var other: i32 = 7;
    pointer = &other;
    try w.print("pointer rebound to other: *pointer = {d}\n", .{pointer.*});

    var array = [_]i32{ 1, 2, 3, 7 };
    const p: [*]i32 = &array; // a many-item pointer allows indexing from the start
    try w.print("element 4 through an array pointer: {d}\n", .{p[3]});

    var x = Cell{ .value = 0 };
    const alias: *Cell = &x;
    x.value = 5;
    try w.print("alias of an object sees the change: {d}\n", .{alias.value});

    var arr = [_]i32{ 1, 2, 3 };
    const same: *[3]i32 = &arr;
    arr[0] = 99;
    const copy = arr; // arrays are values: assignment copies
    arr[1] = 77;
    try w.print("arr = {d} {d} {d}, alias = {d} {d} {d}, copy = {d} {d} {d}\n", .{ arr[0], arr[1], arr[2], same[0], same[1], same[2], copy[0], copy[1], copy[2] });

    var nullable: ?*i32 = &v;
    nullable = null;
    try w.print("pointer is null: {}\n", .{nullable == null});
    try w.flush();
}
