// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
const std = @import("std");

const MathFunction = *const fn (f64) f64;
const IntegrationMethod = *const fn (MathFunction, f64, f64) f64;

fn leftRect(f: MathFunction, x: f64, _: f64) f64 {
    return f(x);
}

fn midRect(f: MathFunction, x: f64, h: f64) f64 {
    return f(x + h / 2);
}

fn rightRect(f: MathFunction, x: f64, h: f64) f64 {
    return f(x + h);
}

fn trapezium(f: MathFunction, x: f64, h: f64) f64 {
    return (f(x) + f(x + h)) / 2;
}

fn simpson(f: MathFunction, x: f64, h: f64) f64 {
    return (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6;
}

fn cube(x: f64) f64 {
    return x * x * x;
}

fn reciprocal(x: f64) f64 {
    return 1 / x;
}

fn identity(x: f64) f64 {
    return x;
}

fn integrate(f: MathFunction, a: f64, b: f64, steps: u32, meth: IntegrationMethod) f64 {
    const h = (b - a) / @as(f64, @floatFromInt(steps));
    var sum: f64 = 0;
    for (0..steps) |i| sum += meth(f, a + @as(f64, @floatFromInt(i)) * h, h);
    return h * sum;
}

const TestCase = struct { a: f64, b: f64, steps: u32, func: MathFunction, func_name: []const u8 };
const Rule = struct { method: IntegrationMethod, name: []const u8 };

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const test_cases = [_]TestCase{
        .{ .a = 0, .b = 1, .steps = 100, .func = cube, .func_name = "cube" },
        .{ .a = 1, .b = 100, .steps = 1000, .func = reciprocal, .func_name = "reciprocal" },
        .{ .a = 0, .b = 5000, .steps = 5_000_000, .func = identity, .func_name = "identity" },
        .{ .a = 0, .b = 6000, .steps = 6_000_000, .func = identity, .func_name = "identity" },
    };
    const rules = [_]Rule{
        .{ .method = leftRect, .name = "leftRect" },
        .{ .method = midRect, .name = "midRect" },
        .{ .method = rightRect, .name = "rightRect" },
        .{ .method = trapezium, .name = "trapezium" },
        .{ .method = simpson, .name = "simpson" },
    };

    for (test_cases) |t| {
        for ([_][]const u8{ "steps", "steps and fractions" }) |note| {
            for (rules) |rule| {
                const result = integrate(t.func, t.a, t.b, t.steps, rule.method);
                try w.print("{s} integrated using {s}\n", .{ t.func_name, rule.name });
                try w.print("  from {d:.1} to {d:.1} ({d} {s}) = {d:.7}\n", .{ t.a, t.b, t.steps, note, result });
            }
        }
    }
    try w.flush();
}
