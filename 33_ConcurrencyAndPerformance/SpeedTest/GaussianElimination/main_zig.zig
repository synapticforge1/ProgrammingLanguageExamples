// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
const std = @import("std");

/// n rows of n + 1 numbers, one after another.
const Equations = struct {
    n: usize,
    width: usize,
    numbers: []f64,

    /// Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
    fn init(gpa: std.mem.Allocator, n: usize) !Equations {
        const e: Equations = .{ .n = n, .width = n + 1, .numbers = try gpa.alloc(f64, n * (n + 1)) };
        var seed: i64 = 1;
        for (0..n) |i| {
            var total: i64 = 0;
            for (e.row(i)[0..n], 0..) |*number, j| {
                seed = @mod(seed * 48271, 2147483647);
                const whole = @mod(seed, 2001) - 1000;
                number.* = @floatFromInt(whole);
                total += whole * @as(i64, @intCast(j % 10 + 1));
            }
            e.row(i)[n] = @floatFromInt(total);
        }
        return e;
    }

    fn row(e: Equations, i: usize) []f64 {
        return e.numbers[i * e.width ..][0..e.width];
    }

    /// Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
    fn pivot(e: Equations, k: usize, from: usize) void {
        var best = k;
        for (k + 1..e.n) |i| {
            if (@abs(e.row(i)[k]) > @abs(e.row(best)[k])) best = i;
        }
        if (best != k) {
            for (e.row(k)[from..], e.row(best)[from..]) |*a, *b| std.mem.swap(f64, a, b);
        }
    }

    /// Finds the answers from the last one to the first.
    fn answers(e: Equations, x: []f64) void {
        var i = e.n;
        while (i > 0) {
            i -= 1;
            const numbers = e.row(i);
            var rest = numbers[e.n];
            for (numbers[i + 1 .. e.n], x[i + 1 ..]) |number, answer| rest -= number * answer;
            x[i] = rest / numbers[i];
        }
    }
};

/// row -= factor * top
fn subtract(noalias row: []f64, noalias top: []const f64, factor: f64) void {
    for (row, top) |*number, t| number.* -= factor * t;
}

/// Clears one column at a time.
fn rowByRow(e: Equations) void {
    for (0..e.n) |k| {
        e.pivot(k, k);
        const top = e.row(k);
        for (k + 1..e.n) |i| {
            const row = e.row(i);
            subtract(row[k + 1 ..], top[k + 1 ..], row[k] / top[k]);
        }
    }
}

/// row -= the sum of eight factors, each times its own row, from column `from` on. A vector holds eight numbers of a row.
fn subtractEight(e: Equations, row: []f64, first: usize, from: usize) void {
    const Eight = @Vector(8, f64);
    var tops: [8][]const f64 = undefined;
    var factors: [8]f64 = undefined;
    for (&tops, &factors, 0..) |*top, *factor, m| {
        top.* = e.row(first + m);
        factor.* = row[first + m];
    }
    var j = from;
    while (j + 8 <= row.len) : (j += 8) {
        var numbers: Eight = row[j..][0..8].*;
        inline for (0..8) |m| numbers -= @as(Eight, @splat(factors[m])) * @as(Eight, tops[m][j..][0..8].*);
        row[j..][0..8].* = numbers;
    }
    while (j < row.len) : (j += 1) {
        for (tops, factors) |top, factor| row[j] -= factor * top[j];
    }
}

/// Clears eight columns at a time.
fn eightColumns(e: Equations) void {
    var first: usize = 0;
    while (first < e.n) : (first += 8) {
        const last = @min(first + 8, e.n);
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for (first..last) |k| {
            e.pivot(k, first);
            const top = e.row(k);
            for (k + 1..e.n) |i| {
                const row = e.row(i);
                row[k] /= top[k];
                subtract(row[k + 1 .. last], top[k + 1 .. last], row[k]);
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for (first + 1..last) |i| {
            for (first..i) |k| subtract(e.row(i)[last..], e.row(k)[last..], e.row(i)[k]);
        }
        for (last..e.n) |i| subtractEight(e, e.row(i), first, last);
    }
}

fn report(init: std.process.Init, w: *std.Io.Writer, name: []const u8, n: usize, eliminate: *const fn (Equations) void) !void {
    const e: Equations = try .init(init.gpa, n);
    defer init.gpa.free(e.numbers);
    const x = try init.gpa.alloc(f64, n);
    defer init.gpa.free(x);
    const start = std.Io.Timestamp.now(init.io, .awake);
    eliminate(e);
    e.answers(x);
    const elapsed = start.durationTo(std.Io.Timestamp.now(init.io, .awake));
    var total: f64 = 0;
    var worst: f64 = 0;
    for (x, 0..) |answer, i| {
        total += answer;
        worst = @max(worst, @abs(answer - @as(f64, @floatFromInt(i % 10 + 1))));
    }
    const verdict = if (worst < 1e-9) "below" else "NOT below";
    try w.print("{s}, {d} equations: sum of the answers = {d:.6}, largest error {s} 0.000000001\n", .{ name, n, total, verdict });
    const ms = @as(f64, @floatFromInt(elapsed.toNanoseconds())) / 1e6;
    std.debug.print("{s}, {d} equations: {d:.3} ms\n", .{ name, n, ms });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try report(init, w, "Row by row", 500, rowByRow);
    try report(init, w, "Fastest form", 500, eightColumns);
    try w.flush();
}
