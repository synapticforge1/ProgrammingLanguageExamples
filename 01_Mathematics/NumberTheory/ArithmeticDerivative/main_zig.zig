// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// writes the prime factors of n (ascending, with repeats) into f and returns how many
fn primeFactors(n0: u64, f: []u64) usize {
    var n = n0;
    var count: usize = 0;
    if (n < 2) return 0;
    const inc = [8]u64{ 4, 2, 4, 2, 4, 6, 2, 6 };
    while (n % 2 == 0) {
        f[count] = 2;
        count += 1;
        n /= 2;
    }
    while (n % 3 == 0) {
        f[count] = 3;
        count += 1;
        n /= 3;
    }
    while (n % 5 == 0) {
        f[count] = 5;
        count += 1;
        n /= 5;
    }
    var k: u64 = 7;
    var i: usize = 0;
    while (k * k <= n) {
        if (n % k == 0) {
            f[count] = k;
            count += 1;
            n /= k;
        } else {
            k += inc[i];
            i = (i + 1) % 8;
        }
    }
    if (n > 1) {
        f[count] = n;
        count += 1;
    }
    return count;
}

fn D(n: f64) f64 {
    if (n < 0) return -D(-n);
    if (n < 2) return 0;
    var f: [80]u64 = undefined;
    var length: usize = 0;
    if (n < 1e19) {
        length = primeFactors(@intFromFloat(n), &f);
    } else {
        const g: u64 = @intFromFloat(n / 100);
        length = primeFactors(g, &f);
        f[length] = 2;
        f[length + 1] = 2;
        f[length + 2] = 5;
        f[length + 3] = 5;
        length += 4;
    }
    if (length == 1) return 1;
    if (length == 2) return @floatFromInt(f[0] + f[1]);
    const first: f64 = @floatFromInt(f[0]);
    const d = n / first;
    return D(d) * first + d;
}

// a signed integer with a width prints a "+" sign in this Zig, so the number is formatted plain and padded by hand
fn padded(w: *std.Io.Writer, v: i64, width: usize) !void {
    var tmp: [24]u8 = undefined;
    const s = try std.fmt.bufPrint(&tmp, "{}", .{v});
    var pad = width -| s.len;
    while (pad > 0) : (pad -= 1) try w.writeByte(' ');
    try w.writeAll(s);
}

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var ad: [200]i64 = undefined;
    var n: i32 = -99;
    while (n <= 100) : (n += 1) {
        ad[@intCast(n + 99)] = @intFromFloat(D(@floatFromInt(n)));
    }
    for (ad, 0..) |v, idx| {
        try padded(w, v, 4);
        try w.writeByte(' ');
        if ((idx + 1) % 10 == 0) try w.print("\n", .{});
    }
    try w.print("\n", .{});
    var pow: f64 = 1;
    var m: u32 = 1;
    while (m <= 20) : (m += 1) {
        pow *= 10;
        try w.print("D(10^{d:>2}) / 7 = {d:.0}\n", .{ m, D(pow) / 7 });
    }
    try w.flush();
}
