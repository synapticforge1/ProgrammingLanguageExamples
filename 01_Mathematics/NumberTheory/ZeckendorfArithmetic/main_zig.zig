// Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The Python's + and - change the left number in place, so they are plusAssign and minusAssign here; shift counts are masked with & 31 as main_py.py does.
const std = @import("std");

const dig = [_][]const u8{ "00", "01", "10" };
const dig1 = [_][]const u8{ "", "1", "10" };

fn shr(v: i32, n: i32) i32 {
    return v >> @as(u5, @intCast(n & 31));
}

fn shl(v: i32, n: i32) i32 {
    return v << @as(u5, @intCast(n & 31));
}

const Zeckendorf = struct {
    d_val: i32,
    d_len: i32,

    fn init(x: []const u8) Zeckendorf {
        var z = Zeckendorf{ .d_val = 0, .d_len = 0 };
        var q: i32 = 1;
        var i: i32 = @as(i32, @intCast(x.len)) - 1;
        z.d_len = @divTrunc(i, 2);
        while (i >= 0) {
            z.d_val += (@as(i32, x[@intCast(i)]) - '0') * q;
            q *= 2;
            i -= 1;
        }
        return z;
    }

    fn a(self: *Zeckendorf, n: i32) void {
        var i = n;
        while (true) {
            if (self.d_len < i) self.d_len = i;
            const j = shr(self.d_val, i * 2) & 3;
            if (j == 0 or j == 1) return;
            if (j == 2) {
                if ((shr(self.d_val, (i + 1) * 2) & 1) != 1) return;
                self.d_val += shl(1, i * 2 + 1);
                return;
            }
            if (j == 3) {
                self.d_val = self.d_val & ~shl(3, i * 2);
                self.b((i + 1) * 2);
            }
            i += 1;
        }
    }

    fn b(self: *Zeckendorf, pos: i32) void {
        if (pos == 0) {
            self.inc();
            return;
        }
        if ((shr(self.d_val, pos) & 1) == 0) {
            self.d_val += shl(1, pos);
            self.a(@divTrunc(pos, 2));
            if (pos > 1) self.a(@divTrunc(pos, 2) - 1);
        } else {
            self.d_val = self.d_val & ~shl(1, pos);
            self.b(pos + 1);
            self.b(pos - (if (pos > 1) @as(i32, 2) else 1));
        }
    }

    fn c(self: *Zeckendorf, pos: i32) void {
        if ((shr(self.d_val, pos) & 1) == 1) {
            self.d_val = self.d_val & ~shl(1, pos);
            return;
        }
        self.c(pos + 1);
        if (pos > 0) {
            self.b(pos - 1);
        } else {
            self.inc();
        }
    }

    fn inc(self: *Zeckendorf) void {
        self.d_val += 1;
        self.a(0);
    }

    fn plusAssign(self: *Zeckendorf, rhs: Zeckendorf) void {
        var gn: i32 = 0;
        while (gn < (rhs.d_len + 1) * 2) : (gn += 1) {
            if ((shr(rhs.d_val, gn) & 1) == 1) self.b(gn);
        }
    }

    fn minusAssign(self: *Zeckendorf, rhs: Zeckendorf) void {
        var gn: i32 = 0;
        while (gn < (rhs.d_len + 1) * 2) : (gn += 1) {
            if ((shr(rhs.d_val, gn) & 1) == 1) self.c(gn);
        }
        while ((shr(self.d_val, self.d_len * 2) & 3) == 0 or self.d_len == 0) {
            self.d_len -= 1;
        }
    }

    fn timesAssign(self: *Zeckendorf, rhs: Zeckendorf) void {
        var na = rhs;
        var nb = rhs;
        var nr = Zeckendorf.init("0");
        var i: i32 = 0;
        while (i < (self.d_len + 1) * 2) : (i += 1) {
            if ((shr(self.d_val, i) & 1) > 0) nr.plusAssign(nb);
            const nt = nb;
            nb.plusAssign(na);
            na = nt;
        }
        self.* = nr;
    }

    fn write(self: Zeckendorf, w: *std.Io.Writer) !void {
        if (self.d_val == 0) {
            try w.writeAll("0");
            return;
        }
        var idx: usize = @intCast(shr(self.d_val, self.d_len * 2) & 3);
        try w.writeAll(dig1[idx]);
        var i = self.d_len - 1;
        while (i >= 0) : (i -= 1) {
            idx = @intCast(shr(self.d_val, i * 2) & 3);
            try w.writeAll(dig[idx]);
        }
    }
};

fn show(w: *std.Io.Writer, g: Zeckendorf) !void {
    try g.write(w);
    try w.writeAll("\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    try w.writeAll("Addition:\n");
    var g = Zeckendorf.init("10");
    g.plusAssign(Zeckendorf.init("10"));
    try show(w, g);
    g.plusAssign(Zeckendorf.init("10"));
    try show(w, g);
    g.plusAssign(Zeckendorf.init("1001"));
    try show(w, g);
    g.plusAssign(Zeckendorf.init("1000"));
    try show(w, g);
    g.plusAssign(Zeckendorf.init("10101"));
    try show(w, g);

    try w.writeAll("\nSubtraction:\n");
    g = Zeckendorf.init("1000");
    g.minusAssign(Zeckendorf.init("101"));
    try show(w, g);
    g = Zeckendorf.init("10101010");
    g.minusAssign(Zeckendorf.init("1010101"));
    try show(w, g);

    try w.writeAll("\nMultiplication:\n");
    g = Zeckendorf.init("1001");
    g.timesAssign(Zeckendorf.init("101"));
    try show(w, g);
    g = Zeckendorf.init("101010");
    g.plusAssign(Zeckendorf.init("101"));
    try show(w, g);

    try w.flush();
}
