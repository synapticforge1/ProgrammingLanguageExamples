// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const N = 4;
const NPERM = 24; // N!
const Matrix = [N][N]f64;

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

// johnson_trotter: the state lives in a struct because Zig has no nested functions
const Perms = struct {
    p: [N]usize = .{ 0, 1, 2, 3 }, // permutation
    q: [N]usize = .{ 0, 1, 2, 3 }, // inverse permutation
    d: [N]i32 = .{ -1, -1, -1, -1 }, // direction = 1 or -1
    sign: i32 = 1,
    count: usize = 0,
    perms: [NPERM][N]usize = undefined,
    signs: [NPERM]i32 = undefined,

    fn permute(self: *Perms, k: usize) void {
        if (k >= N) {
            self.perms[self.count] = self.p;
            self.signs[self.count] = self.sign;
            self.count += 1;
            self.sign *= -1;
            return;
        }
        self.permute(k + 1);
        var i: usize = 0;
        while (i < k) : (i += 1) {
            const idx: usize = @intCast(@as(i64, @intCast(self.q[k])) + self.d[k]);
            const z = self.p[idx];
            self.p[self.q[k]] = z;
            self.p[idx] = k;
            self.q[z] = self.q[k];
            self.q[k] = idx;
            self.permute(k + 1);
        }
        self.d[k] *= -1;
    }
};

fn determinant(m: Matrix) f64 {
    var jt = Perms{};
    jt.permute(0);
    var sum: f64 = 0.0;
    for (0..jt.count) |i| {
        var prod: f64 = 1.0;
        for (0..N) |j| prod *= m[j][jt.perms[i][j]];
        sum += @as(f64, @floatFromInt(jt.signs[i])) * prod;
    }
    return sum;
}

fn cramer(m: Matrix, d: [N]f64) [N]f64 {
    const divisor = determinant(m);
    var v: [N]f64 = undefined;
    for (0..N) |i| {
        var num = m;
        for (0..N) |j| num[j][i] = d[j];
        v[i] = determinant(num) / divisor;
    }
    return v;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const m: Matrix = .{
        .{ 2.0, -1.0, 5.0, 1.0 },
        .{ 3.0, 2.0, 2.0, -6.0 },
        .{ 1.0, 3.0, 3.0, -1.0 },
        .{ 5.0, -2.0, -3.0, 3.0 },
    };
    const d: [N]f64 = .{ -3.0, -32.0, -47.0, 49.0 };
    const r = cramer(m, d);
    var b: [4][64]u8 = undefined;
    try w.print("w = {s}, x = {s}, y = {s}, z = {s}\n", .{ fmt(r[0], &b[0]), fmt(r[1], &b[1]), fmt(r[2], &b[2]), fmt(r[3], &b[3]) });
    try w.flush();
}
