// Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// An uncertain number: a value with a one-sigma error (delta). The "C" methods take a plain number.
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

const I = struct {
    value: f64,
    delta: f64,

    fn init(value: f64, delta: f64) I {
        return .{ .value = value, .delta = @abs(delta) };
    }

    fn reciprocal(self: I) I {
        return init(1.0 / self.value, self.delta / (self.value * self.value));
    }

    fn neg(self: I) I {
        return init(-self.value, self.delta);
    }

    fn add(self: I, other: I) I {
        return init(self.value + other.value, @sqrt(self.delta * self.delta + other.delta * other.delta));
    }

    fn addC(self: I, c: f64) I {
        return init(self.value + c, self.delta);
    }

    fn sub(self: I, other: I) I {
        return self.add(other.neg());
    }

    fn subC(self: I, c: f64) I {
        return self.addC(-c);
    }

    fn mul(self: I, other: I) I {
        const f = self.value * other.value;
        const p = self.delta / self.value;
        const q = other.delta / other.value;
        return init(f, f * @sqrt(p * p + q * q));
    }

    fn mulC(self: I, c: f64) I {
        return init(self.value * c, self.delta * c);
    }

    fn div(self: I, other: I) I {
        return self.mul(other.reciprocal());
    }

    fn divC(self: I, c: f64) I {
        return init(self.value / c, self.delta / c);
    }

    fn pow(self: I, c: f64) I {
        const f = std.math.pow(f64, self.value, c);
        return init(f, f * c * (self.delta / self.value));
    }

    // each value is printed by fmt (D74: 14 significant digits)
    pub fn format(self: I, w: *std.Io.Writer) std.Io.Writer.Error!void {
        var b1: [64]u8 = undefined;
        var b2: [64]u8 = undefined;
        try w.print("I(value={s}, delta={s})", .{ fmt(self.value, &b1), fmt(self.delta, &b2) });
    }
};

fn distance(p1: [2]I, p2: [2]I) I {
    const dx = p1[0].sub(p2[0]);
    const dy = p1[1].sub(p2[1]);
    return dx.pow(2).add(dy.pow(2)).pow(0.5);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const x1 = I.init(100, 1.1);
    const x2 = I.init(200, 2.2);
    const y1 = I.init(50, 1.2);
    const y2 = I.init(100, 2.3);

    const p1 = [2]I{ x1, y1 };
    const p2 = [2]I{ x2, y2 };
    try w.print("Distance between points\n", .{});
    try w.print("  p1: ({f}, {f})\n", .{ p1[0], p1[1] });
    try w.print("  and p2: ({f}, {f})\n", .{ p2[0], p2[1] });
    try w.print("  = {f}\n", .{distance(p1, p2)});
    try w.flush();
}
