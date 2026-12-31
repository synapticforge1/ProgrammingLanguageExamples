// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const max_len = 8;

const Narcissistics = struct {
    power: [10]u64 = std.mem.zeroes([10]u64),
    dsum: [max_len + 1]u64 = std.mem.zeroes([max_len + 1]u64),
    count: [10]u32 = std.mem.zeroes([10]u32),
    len: usize = 0,
    results: [64]u64 = undefined,
    nres: usize = 0,

    fn checkPerm(self: *Narcissistics) void {
        var out = std.mem.zeroes([10]u32);
        var buf: [32]u8 = undefined;
        const s = std.fmt.bufPrint(&buf, "{d}", .{self.dsum[0]}) catch unreachable;
        for (s) |d| {
            const c = d - '0';
            out[c] += 1;
            if (out[c] > self.count[c]) return;
        }
        if (s.len == self.len) {
            self.results[self.nres] = self.dsum[0];
            self.nres += 1;
        }
    }

    fn narc2(self: *Narcissistics, pos: usize, start: usize) void {
        if (pos == 0) {
            self.checkPerm();
            return;
        }
        var d = start;
        while (true) {
            self.dsum[pos - 1] = self.dsum[pos] + self.power[d];
            self.count[d] += 1;
            self.narc2(pos - 1, d);
            self.count[d] -= 1;
            if (d == 0) break;
            d -= 1;
        }
    }

    fn show(self: *Narcissistics, n: usize, w: *std.Io.Writer) !void {
        self.len = n;
        self.nres = 0;
        for (&self.power, 0..) |*p, i| {
            var v: u64 = 1;
            for (0..n) |_| v *= i;
            p.* = v;
        }
        self.dsum[n] = 0;
        self.narc2(n, 9);
        std.mem.sort(u64, self.results[0..self.nres], {}, std.sort.asc(u64));
        try w.print("length {d}: ", .{n});
        for (self.results[0..self.nres]) |r| try w.print("{d} ", .{r});
        try w.print("\n", .{});
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var narc = Narcissistics{};
    for (1..max_len + 1) |i| try narc.show(i, w);
    try w.flush();
}
