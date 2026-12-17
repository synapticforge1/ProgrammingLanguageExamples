// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Transliterated from main_kt.kt (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no optional, named or variadic arguments: a struct with default fields stands in for the first two and a
// slice for the third; a comptime-known function pointer is the first-class value; partial application is a struct.
const std = @import("std");

var w: *std.Io.Writer = undefined;

fn fun1() !void {
    try w.print("No arguments\n", .{});
}

fn fun2(i: i32) !void {
    try w.print("One argument = {d}\n", .{i});
}

const F3 = struct { i: i32, j: i32 = 0 };
fn fun3(a: F3) !void {
    try w.print("One required argument = {d}, one optional argument = {d}\n", .{ a.i, a.j });
}

fn fun4(v: []const i32) !void {
    try w.print("Variable number of arguments = [", .{});
    for (v, 0..) |x, k| {
        if (k > 0) try w.print(", ", .{});
        try w.print("{d}", .{x});
    }
    try w.print("]\n", .{});
}

fn fun5(i: i32) i32 {
    return i * i;
}

fn fun6(i: i32, f: *const fn (i32) i32) i32 {
    return f(i);
}

fn fun7(i: i32) f64 {
    return @as(f64, @floatFromInt(i)) / 2.0;
}

const Fun8 = struct {
    x: []const u8,
    fn call(self: Fun8, y: []const u8) !void {
        try w.print("{s} {s}\n", .{ self.x, y });
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    w = &fw.interface;

    try fun1(); // no arguments
    try fun2(2); // fixed number of arguments, one here
    try fun3(.{ .i = 3 }); // optional argument, default value used here
    try fun4(&[_]i32{ 4, 5, 6 }); // variable number of arguments
    try fun3(.{ .j = 8, .i = 7 }); // named arguments (struct fields), order unimportant
    const b = false;
    if (b) try fun1() else try fun2(9); // statement context
    try w.print("{d}\n", .{1 + fun6(4, &fun5) + 3}); // first class context within an expression
    try w.print("{d}\n", .{fun5(5)}); // obtaining return value
    try w.print("{d}\n", .{@as(i32, @intFromFloat(@round(@as(f64, 2.6))))}); // built-in function
    try fun1(); // subroutine (void)
    try w.print("{d}\n", .{fun7(11)});
    try (Fun8{ .x = "Hello" }).call("world"); // partial application
    try w.flush();
}
