// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
const std = @import("std");

const Allocator = std.mem.Allocator;
const Slope = fn (f64, f64) f64;
const end_time = 10.0;

fn float(n: usize) f64 {
    return @floatFromInt(n);
}

fn slope(t: f64, y: f64) f64 {
    return t * @sqrt(y);
}

// The textbook form: works for any slope function and keeps every point.
fn general(gpa: Allocator, comptime f: Slope, steps: usize) !f64 {
    const h = end_time / float(steps);
    const ys = try gpa.alloc(f64, steps + 1);
    defer gpa.free(ys);
    ys[0] = 1;
    for (0..steps) |i| {
        const t = float(i) * h;
        const y = ys[i];
        const k1 = h * f(t, y);
        const k2 = h * f(t + h / 2, y + k1 / 2);
        const k3 = h * f(t + h / 2, y + k2 / 2);
        const k4 = h * f(t + h, y + k3);
        ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6;
    }
    return ys[steps];
}

// The same method with the slope written into the loop, and only the last point kept.
fn writtenOut(start: f64, steps: usize) f64 {
    const h = end_time / float(steps);
    const half = h / 2;
    const sixth = h / 6;
    var y = start;
    for (0..steps) |i| {
        const t = float(i) * h;
        const mid = t + half;
        const a = t * @sqrt(y);
        const b = mid * @sqrt(y + half * a);
        const c = mid * @sqrt(y + half * b);
        const d = (t + h) * @sqrt(y + h * c);
        y += sixth * (a + 2 * (b + c) + d);
    }
    return y;
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
fn extrapolation(comptime f: Slope, steps: usize) f64 {
    const h = end_time / float(steps);
    var y: f64 = 1;
    var table: [7]f64 = undefined;
    for (0..steps) |i| {
        const t = float(i) * h;
        const first = f(t, y);
        for (0..table.len) |k| {
            const parts = 2 * (k + 1);
            const part = h / float(parts);
            var before = y;
            var now = y + part * first;
            for (1..parts) |s| {
                const next = before + 2 * part * f(t + float(s) * part, now);
                before = now;
                now = next;
            }
            table[k] = (before + now + part * f(t + h, now)) / 2;
            var j = k;
            while (j > 0) {
                j -= 1;
                const ratio = float(parts) / float(2 * (j + 1));
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1);
            }
        }
        y = table[0];
    }
    return y;
}

// Finishes one start value before it begins the next.
fn oneByOne(ys: []f64, steps: usize) void {
    for (ys) |*y| y.* = writtenOut(y.*, steps);
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so a vector holds
// eight of them. The processor splits it over several registers, which keeps its square root units busy.
fn sideBySide(ys: []f64, steps: usize) void {
    const width = 8;
    const Values = @Vector(width, f64);
    const h = end_time / float(steps);
    const inVectors = ys.len - ys.len % width;
    for (0..steps) |step| {
        const t = float(step) * h;
        var i: usize = 0;
        while (i < inVectors) : (i += width) {
            ys[i..][0..width].* = oneStep(Values, ys[i..][0..width].*, t, h);
        }
        for (ys[inVectors..]) |*y| y.* = oneStep(f64, y.*, t, h);
    }
}

// One step for a single number or for a vector of them.
inline fn oneStep(comptime T: type, y: T, t: f64, h: f64) T {
    const all = struct {
        inline fn all(x: f64) T {
            return if (T == f64) x else @splat(x);
        }
    }.all;
    const a = all(t) * @sqrt(y);
    const b = all(t + h / 2) * @sqrt(y + all(h / 2) * a);
    const c = all(t + h / 2) * @sqrt(y + all(h / 2) * b);
    const d = all(t + h) * @sqrt(y + all(h) * c);
    return y + all(h / 6) * (a + all(2) * (b + c) + d);
}

fn runGeneral(gpa: Allocator, steps: usize) !f64 {
    return general(gpa, slope, steps);
}

fn runWrittenOut(_: Allocator, steps: usize) !f64 {
    return writtenOut(1, steps);
}

fn runExtrapolation(_: Allocator, steps: usize) !f64 {
    return extrapolation(slope, steps);
}

fn milliseconds(init: std.process.Init, start: std.Io.Timestamp) f64 {
    const elapsed = start.durationTo(std.Io.Timestamp.now(init.io, .awake));
    return @as(f64, @floatFromInt(elapsed.toNanoseconds())) / 1e6;
}

fn reportOne(init: std.process.Init, w: *std.Io.Writer, name: []const u8, steps: usize, comptime solve: anytype) !void {
    const start = std.Io.Timestamp.now(init.io, .awake);
    const y = try solve(init.gpa, steps);
    const ms = milliseconds(init, start);
    // Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
    const units: i64 = @intFromFloat((y - 676) * 0x1p43);
    try w.print("One start value, {s}, {d} steps: y(10) = {d:.6}, off by {d} units in the last place\n", .{ name, steps, y, units });
    std.debug.print("One start value, {s}, {d} steps: {d:.3} ms\n", .{ name, steps, ms });
}

fn reportMany(init: std.process.Init, w: *std.Io.Writer, name: []const u8, steps: usize, comptime solve: fn ([]f64, usize) void) !void {
    var ys: [1000]f64 = undefined;
    for (&ys, 0..) |*y, i| y.* = 1 + float(i) / 100;
    const start = std.Io.Timestamp.now(init.io, .awake);
    solve(&ys, steps);
    const ms = milliseconds(init, start);
    var total: f64 = 0;
    for (ys) |y| total += y;
    try w.print("{d} start values, {s}, {d} steps: sum of y(10) = {d:.6}\n", .{ ys.len, name, steps, total });
    std.debug.print("{d} start values, {s}, {d} steps: {d:.3} ms\n", .{ ys.len, name, steps, ms });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try reportOne(init, w, "general", 1000000, runGeneral);
    try reportOne(init, w, "written out", 1000000, runWrittenOut);
    try reportOne(init, w, "extrapolation", 10, runExtrapolation);
    try reportMany(init, w, "one by one", 1000, oneByOne);
    try reportMany(init, w, "side by side", 1000, sideBySide);
    try w.flush();
}
