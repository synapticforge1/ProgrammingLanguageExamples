// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig's {d} prints the shortest form and {e} does not match "%g", so fmtG writes C's "%g" (6 significant digits) by hand for the values here.
const std = @import("std");

const Complex = struct {
    re: f64,
    im: f64,
    fn conjugate(self: Complex) Complex {
        return .{ .re = self.re, .im = -self.im };
    }
    fn plus(self: Complex, b: Complex) Complex {
        return .{ .re = self.re + b.re, .im = self.im + b.im };
    }
    fn times(self: Complex, b: Complex) Complex {
        return .{ .re = self.re * b.re - self.im * b.im, .im = self.re * b.im + self.im * b.re };
    }
};

const Matrix = struct {
    rows: usize,
    cols: usize,
    e: [9]Complex = @splat(.{ .re = 0, .im = 0 }),
    fn at(self: *const Matrix, i: usize, j: usize) Complex {
        return self.e[i * self.cols + j];
    }
    fn set(self: *Matrix, i: usize, j: usize, v: Complex) void {
        self.e[i * self.cols + j] = v;
    }
};

fn conjugateTranspose(m: Matrix) Matrix {
    var r = Matrix{ .rows = m.cols, .cols = m.rows };
    for (0..m.cols) |i| {
        for (0..m.rows) |j| r.set(i, j, m.at(j, i).conjugate());
    }
    return r;
}

fn mmul(a: Matrix, b: Matrix) Matrix {
    var r = Matrix{ .rows = a.rows, .cols = b.cols };
    for (0..a.rows) |i| {
        for (0..b.cols) |j| {
            var sum = Complex{ .re = 0, .im = 0 };
            for (0..a.cols) |k| sum = sum.plus(a.at(i, k).times(b.at(k, j)));
            r.set(i, j, sum);
        }
    }
    return r;
}

fn identity(n: usize) Matrix {
    var r = Matrix{ .rows = n, .cols = n };
    for (0..n) |i| r.set(i, i, .{ .re = 1, .im = 0 });
    return r;
}

fn isEqual(a: Matrix, b: Matrix) bool {
    if (a.rows != b.rows or a.cols != b.cols) return false;
    for (0..a.rows) |i| {
        for (0..a.cols) |j| {
            const x = a.at(i, j);
            const y = b.at(i, j);
            if (!(@abs(x.re - y.re) < 1e-14 and @abs(x.im - y.im) < 1e-14)) return false;
        }
    }
    return true;
}

fn isHermitian(m: Matrix, ct: Matrix) bool {
    return isEqual(m, ct);
}
fn isNormal(m: Matrix, ct: Matrix) bool {
    return isEqual(mmul(m, ct), mmul(ct, m));
}
fn isUnitary(m: Matrix, ct: Matrix) bool {
    const mct = mmul(m, ct);
    const ctm = mmul(ct, m);
    const ident = identity(mct.rows);
    return isEqual(mct, ctm) and isEqual(mct, ident);
}

fn yn(b: bool) []const u8 {
    return if (b) "True" else "False";
}

// C printf "%g" (6 significant digits) for the values here; plus = always show a sign. Writes into buf and returns the used part.
fn fmtG(buf: []u8, x: f64, plus: bool) []const u8 {
    const neg = std.math.signbit(x);
    const sign: []const u8 = if (neg) "-" else if (plus) "+" else "";
    const a = @abs(x);
    var n: usize = 0;
    @memcpy(buf[0..sign.len], sign);
    n += sign.len;
    if (a == 0.0) {
        buf[n] = '0';
        return buf[0 .. n + 1];
    }
    var t = a;
    var e: i32 = 0;
    while (t >= 10.0) {
        t /= 10.0;
        e += 1;
    }
    while (t < 1.0) {
        t *= 10.0;
        e -= 1;
    }
    const decimals: usize = @intCast(@max(0, 5 - e));
    var p: f64 = 1.0;
    for (0..decimals) |_| p *= 10.0;
    const scaled: u64 = @intFromFloat(@round(a * p));
    var digits: [32]u8 = undefined;
    const ds = std.fmt.bufPrint(&digits, "{d}", .{scaled}) catch unreachable;
    var body: [40]u8 = undefined;
    var bl: usize = 0;
    if (decimals == 0) {
        @memcpy(body[0..ds.len], ds);
        bl = ds.len;
    } else {
        var padded: [40]u8 = undefined;
        var pl: usize = 0;
        if (ds.len < decimals + 1) {
            for (0..decimals + 1 - ds.len) |_| {
                padded[pl] = '0';
                pl += 1;
            }
        }
        @memcpy(padded[pl .. pl + ds.len], ds);
        pl += ds.len;
        const ip = pl - decimals;
        @memcpy(body[0..ip], padded[0..ip]);
        body[ip] = '.';
        @memcpy(body[ip + 1 .. ip + 1 + decimals], padded[ip..pl]);
        bl = pl + 1;
        while (body[bl - 1] == '0') bl -= 1;
        if (body[bl - 1] == '.') bl -= 1;
    }
    @memcpy(buf[n .. n + bl], body[0..bl]);
    return buf[0 .. n + bl];
}

fn field(buf: []u8, c: Complex) []const u8 {
    var b1: [48]u8 = undefined;
    var b2: [48]u8 = undefined;
    const r = fmtG(&b1, c.re, false);
    const i = fmtG(&b2, c.im, true);
    return std.fmt.bufPrint(buf, "{s}{s}j", .{ r, i }) catch unreachable;
}

fn printm(w: *std.Io.Writer, comment: []const u8, m: Matrix) !void {
    try w.print("{s}\n", .{comment});
    var width: usize = 0;
    for (0..m.rows) |i| {
        for (0..m.cols) |j| {
            var b: [100]u8 = undefined;
            width = @max(width, field(&b, m.at(i, j)).len);
        }
    }
    for (0..m.rows) |i| {
        for (0..m.cols) |j| {
            var b: [100]u8 = undefined;
            const f = field(&b, m.at(i, j));
            if (j > 0) try w.writeAll(", ");
            for (0..width - f.len) |_| try w.writeByte(' ');
            try w.writeAll(f);
        }
        try w.writeByte('\n');
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const x = @sqrt(@as(f64, 2.0)) / 2.0;
    var m1 = Matrix{ .rows = 2, .cols = 2 };
    m1.set(0, 0, .{ .re = 3, .im = 0 });
    m1.set(0, 1, .{ .re = 2, .im = 1 });
    m1.set(1, 0, .{ .re = 2, .im = -1 });
    m1.set(1, 1, .{ .re = 1, .im = 0 });
    var m2 = Matrix{ .rows = 3, .cols = 3 };
    const d2 = [3][3]f64{ .{ 1, 1, 0 }, .{ 0, 1, 1 }, .{ 1, 0, 1 } };
    for (0..3) |i| {
        for (0..3) |j| m2.set(i, j, .{ .re = d2[i][j], .im = 0 });
    }
    var m3 = Matrix{ .rows = 3, .cols = 3 };
    m3.set(0, 0, .{ .re = x, .im = 0 });
    m3.set(0, 1, .{ .re = x, .im = 0 });
    m3.set(1, 0, .{ .re = 0, .im = -x });
    m3.set(1, 1, .{ .re = 0, .im = x });
    m3.set(2, 2, .{ .re = 0, .im = 1 });

    for ([_]Matrix{ m1, m2, m3 }) |matrix| {
        try w.writeByte('\n');
        try printm(w, "Matrix:", matrix);
        const ct = conjugateTranspose(matrix);
        try printm(w, "Its conjugate transpose:", ct);
        try w.print("Hermitian? {s}.\n", .{yn(isHermitian(matrix, ct))});
        try w.print("Normal?    {s}.\n", .{yn(isNormal(matrix, ct))});
        try w.print("Unitary?   {s}.\n", .{yn(isUnitary(matrix, ct))});
    }
    try w.flush();
}
