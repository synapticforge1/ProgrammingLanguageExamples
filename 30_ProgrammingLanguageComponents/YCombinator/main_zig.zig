// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Transliterated from main_c.c (the Rosetta Code Zig solution does not build with Zig 0.17: std.io.getStdOut is gone, and Zig has no closures). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Zig has no closures, so (as in the C solution) a function value is a struct
// holding a function pointer and the value it closes over (itself, for Y).
const Func = struct {
    fnp: ?*const fn (*Func, i64) i64,
    self: ?*Func,
};

fn call(f: *Func, n: i64) i64 {
    return f.fnp.?(f, n);
}

fn Y(f: *const fn (*Func, i64) i64, g: *Func) *Func {
    g.* = .{ .fnp = f, .self = g };
    return g;
}

fn fac(self: *Func, n: i64) i64 {
    return if (n > 1) n * call(self.self.?, n - 1) else 1;
}

fn fib(self: *Func, n: i64) i64 {
    return if (n > 2) call(self.self.?, n - 1) + call(self.self.?, n - 2) else 1;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var slot: Func = undefined;
    var f = Y(&fac, &slot);
    try w.print("Factorial(1..10)   : ", .{});
    var i: i64 = 1;
    while (i <= 10) : (i += 1) {
        if (i > 1) try w.print("  ", .{});
        try w.print("{d}", .{call(f, i)});
    }
    f = Y(&fib, &slot);
    try w.print("\nFibonacci(1..10)   : ", .{});
    i = 1;
    while (i <= 10) : (i += 1) {
        if (i > 1) try w.print("  ", .{});
        try w.print("{d}", .{call(f, i)});
    }
    try w.print("\n", .{});
    try w.flush();
}
