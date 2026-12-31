// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// x rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (for 1e-9 <= |x| < 1e14, where the scale is an exact power of ten)
fn r14(x: f64) f64 {
    if (x == 0) return x;
    const a = @abs(x);
    var s: f64 = 1.0;
    while (a * s < 1.0e13) s *= 10.0;
    while (a * s >= 1.0e14) s /= 10.0;
    const v = a * s;
    var n = @floor(v);
    const d = v - n;
    if (d > 0.5 or (d == 0.5 and @mod(n, 2.0) == 1.0)) n += 1.0;
    return if (x < 0) -(n / s) else n / s;
}

// writes the shortest form like Python's repr: ".0" on a whole number, two exponent digits below 0.0001
fn num(w: *std.Io.Writer, x: f64) !void {
    const v = r14(x);
    var buf: [64]u8 = undefined;
    if (v != 0 and @abs(v) < 1.0e-4) {
        const s = try std.fmt.bufPrint(&buf, "{e}", .{v});
        const e = std.mem.indexOf(u8, s, "e-").?;
        try w.print("{s}e-{s}{s}", .{ s[0..e], if (s.len - e == 3) "0" else "", s[e + 2 ..] });
    } else {
        const s = try std.fmt.bufPrint(&buf, "{d}", .{v});
        try w.print("{s}{s}", .{ s, if (std.mem.indexOfScalar(u8, s, '.') == null) ".0" else "" });
    }
}

const Complex = struct {
    r: f64,
    i: f64,

    fn print(self: Complex, w: *std.Io.Writer) !void {
        if (self.i == 0.0) return num(w, self.r);
        if (self.r != 0.0) {
            try num(w, self.r);
            try w.writeAll(" + ");
        }
        try num(w, self.i);
        try w.writeAll("i");
    }
};

const Solution = union(enum) {
    real: [2]f64,
    complex: [2]Complex,

    fn print(self: Solution, w: *std.Io.Writer) !void {
        switch (self) {
            .real => |x| if (x[0] == x[1]) {
                try w.writeAll("X1,2 = ");
                try num(w, x[0]);
            } else {
                try w.writeAll("X1 = ");
                try num(w, x[0]);
                try w.writeAll(", X2 = ");
                try num(w, x[1]);
            },
            .complex => |x| {
                try w.writeAll("X1 = ");
                try x[0].print(w);
                try w.writeAll(", X2 = ");
                try x[1].print(w);
            },
        }
    }
};

const Equation = struct {
    a: f64,
    b: f64,
    c: f64,

    fn print(self: Equation, w: *std.Io.Writer) !void {
        try w.writeAll("Equation(");
        try num(w, self.a);
        try w.writeAll(", ");
        try num(w, self.b);
        try w.writeAll(", ");
        try num(w, self.c);
        try w.writeAll(")");
    }

    fn quadraticRoots(self: Equation) Solution {
        const a2 = self.a + self.a;
        const d = self.b * self.b - 4.0 * self.a * self.c; // discriminant
        if (d < 0.0) {
            const r = -self.b / a2;
            const i = @sqrt(-d) / a2;
            return .{ .complex = .{ .{ .r = r, .i = i }, .{ .r = r, .i = -i } } };
        }
        // avoid calculating -b +/- sqrt(d), to avoid any
        // subtractive cancellation when it is near zero.
        const r = if (self.b < 0.0) (-self.b + @sqrt(d)) / a2 else (-self.b - @sqrt(d)) / a2;
        return .{ .real = .{ r, self.c / (self.a * r) } };
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const equations = [_]Equation{
        .{ .a = 1.0, .b = 22.0, .c = -1323.0 }, // two distinct real roots
        .{ .a = 6.0, .b = -23.0, .c = 20.0 }, // with a != 1.0
        .{ .a = 1.0, .b = -1.0e9, .c = 1.0 }, // with one root near zero
        .{ .a = 1.0, .b = 2.0, .c = 1.0 }, // one real root (double root)
        .{ .a = 1.0, .b = 0.0, .c = 1.0 }, // two imaginary roots
        .{ .a = 1.0, .b = 1.0, .c = 1.0 }, // two complex roots
    };
    for (equations) |eq| {
        try eq.print(w);
        try w.writeAll("\n");
        try eq.quadraticRoots().print(w);
        try w.writeAll("\n");
    }
    try w.flush();
}
