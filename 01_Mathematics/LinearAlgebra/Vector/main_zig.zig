// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14 digits
// before the point, round that, scale back (assumes 1e-9 < x < 1e14, where the scale is an exact power of ten)
fn r14(x: f64) f64 {
    const neg = x < 0;
    const a = @abs(x);
    var s: f64 = 1.0;
    while (a * s < 1.0e13) s *= 10.0;
    while (a * s >= 1.0e14) s /= 10.0;
    const v = a * s;
    var n = @floor(v);
    const d = v - n;
    if (d > 0.5 or (d == 0.5 and @mod(n, 2.0) == 1.0)) n += 1.0;
    const out = n / s;
    return if (neg) -out else out;
}

// the shortest form of the rounded value, with ".0" on a whole number (Python's repr)
fn fmt(x: f64, buf: []u8) []const u8 {
    const s = std.fmt.bufPrint(buf, "{d}", .{r14(x)}) catch unreachable;
    if (std.mem.indexOfScalar(u8, s, '.') == null) {
        buf[s.len] = '.';
        buf[s.len + 1] = '0';
        return buf[0 .. s.len + 2];
    }
    return s;
}

fn hypotenuse(leg: f64, other_leg: f64) f64 {
    return @sqrt(leg * leg + other_leg * other_leg);
}

const Vector = struct {
    slope: f64,
    length: f64,

    fn angle(self: Vector) f64 {
        return std.math.atan(self.slope);
    }

    fn x(self: Vector) f64 {
        return self.length * @sin(self.angle());
    }

    fn y(self: Vector) f64 {
        return self.length * @cos(self.angle());
    }

    fn add(self: Vector, other: Vector) Vector {
        const new_x = self.x() + other.x();
        const new_y = self.y() + other.y();
        return .{ .slope = new_y / new_x, .length = hypotenuse(new_x, new_y) };
    }

    fn neg(self: Vector) Vector {
        return .{ .slope = self.slope, .length = -self.length };
    }

    fn sub(self: Vector, other: Vector) Vector {
        return self.add(other.neg());
    }

    fn mul(self: Vector, scalar: f64) Vector {
        return .{ .slope = self.slope, .length = self.length * scalar };
    }

    fn div(self: Vector, scalar: f64) Vector {
        return self.mul(1 / scalar);
    }
};

fn show(w: *std.Io.Writer, v: Vector) !void {
    var b1: [64]u8 = undefined;
    var b2: [64]u8 = undefined;
    try w.print("Vector(slope={s}, length={s})\n", .{ fmt(v.slope, &b1), fmt(v.length, &b2) });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const v1 = Vector{ .slope = 1, .length = 1 };

    try w.writeAll("Pretty print:\n");
    try show(w, v1);

    try w.writeAll("\nAddition:\n");
    const v2 = v1.add(v1);
    try show(w, v2);

    try w.writeAll("\nSubtraction:\n");
    try show(w, v2.sub(v1));

    try w.writeAll("\nMultiplication:\n");
    try show(w, v1.mul(2));

    try w.writeAll("\nDivision:\n");
    try show(w, v2.div(2));
    try w.flush();
}
