// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (r14, fmt).
const std = @import("std");

const Circle = struct { x: f64, y: f64, r: f64 };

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

// Van der Corput sequence, term n in the given base
fn vdc(n0: u64, base: u64) f64 {
    var n = n0;
    var v: f64 = 0.0;
    var denom: f64 = 1.0;
    while (n > 0) {
        denom *= @floatFromInt(base);
        const rem = n % base;
        n /= base;
        v += @as(f64, @floatFromInt(rem)) / denom;
    }
    return v;
}

fn boundingBox(cs: []const Circle) [4]f64 {
    var minx: f64 = std.math.inf(f64);
    var maxx: f64 = -std.math.inf(f64);
    var miny: f64 = std.math.inf(f64);
    var maxy: f64 = -std.math.inf(f64);
    for (cs) |c| {
        minx = @min(minx, c.x - c.r);
        maxx = @max(maxx, c.x + c.r);
        miny = @min(miny, c.y - c.r);
        maxy = @max(maxy, c.y + c.r);
    }
    return .{ minx, maxx, miny, maxy };
}

fn circleIsInCircle(c1: Circle, c2: Circle) bool {
    const dx = c2.x - c1.x;
    const dy = c2.y - c1.y;
    return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r);
}

fn byRadiusDesc(_: void, a: Circle, b: Circle) bool {
    return a.r > b.r;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var b1: [64]u8 = undefined;
    var b2: [64]u8 = undefined;
    var b3: [64]u8 = undefined;
    var b4: [64]u8 = undefined;

    var circles = [_]Circle{
        .{ .x = 1.6417233788, .y = 1.6121789534, .r = 0.0848270516 },
        .{ .x = -1.4944608174, .y = 1.2077959613, .r = 1.1039549836 },
        .{ .x = 0.6110294452, .y = -0.6907087527, .r = 0.9089162485 },
        .{ .x = 0.3844862411, .y = 0.2923344616, .r = 0.2375743054 },
        .{ .x = -0.2495892950, .y = -0.3832854473, .r = 1.0845181219 },
        .{ .x = 1.7813504266, .y = 1.6178237031, .r = 0.8162655711 },
        .{ .x = -0.1985249206, .y = -0.8343333301, .r = 0.0538864941 },
        .{ .x = -1.7011985145, .y = -0.1263820964, .r = 0.4776976918 },
        .{ .x = -0.4319462812, .y = 1.4104420482, .r = 0.7886291537 },
        .{ .x = 0.2178372997, .y = -0.9499557344, .r = 0.0357871187 },
        .{ .x = -0.6294854565, .y = -1.3078893852, .r = 0.7653357688 },
        .{ .x = 1.7952608455, .y = 0.6281269104, .r = 0.2727652452 },
        .{ .x = 1.4168575317, .y = 1.0683357171, .r = 1.1016025378 },
        .{ .x = 1.4637371396, .y = 0.9463877418, .r = 1.1846214562 },
        .{ .x = -0.5263668798, .y = 1.7315156631, .r = 1.4428514068 },
        .{ .x = -1.2197352481, .y = 0.9144146579, .r = 1.0727263474 },
        .{ .x = -0.1389358881, .y = 0.1092805780, .r = 0.7350208828 },
        .{ .x = 1.5293954595, .y = 0.0030278255, .r = 1.2472867347 },
        .{ .x = -0.5258728625, .y = 1.3782633069, .r = 1.3495508831 },
        .{ .x = -0.1403562064, .y = 0.2437382535, .r = 1.3804956588 },
        .{ .x = 0.8055826339, .y = -0.0482092025, .r = 0.3327165165 },
        .{ .x = -0.6311979224, .y = 0.7184578971, .r = 0.2491045282 },
        .{ .x = 1.4685857879, .y = -0.8347049536, .r = 1.3670667538 },
        .{ .x = -0.6855727502, .y = 1.6465021616, .r = 1.0593087096 },
        .{ .x = 0.0152957411, .y = 0.0638919221, .r = 0.9771215985 }
    };
    var n: usize = circles.len;
    std.mem.sort(Circle, circles[0..n], {}, byRadiusDesc);

    try w.print("Originally {d} circles\n", .{n});
    var bb = boundingBox(circles[0..n]);
    try w.print("Bounding box: ({s}, {s}, {s}, {s})\n", .{ fmt(bb[0], &b1), fmt(bb[1], &b2), fmt(bb[2], &b3), fmt(bb[3], &b4) });

    var i: usize = 0;
    while (i < n) : (i += 1) {
        var j: usize = n - 1;
        while (j > i) : (j -= 1) {
            if (circleIsInCircle(circles[i], circles[j])) {
                var k = j;
                while (k + 1 < n) : (k += 1) circles[k] = circles[k + 1];
                n -= 1;
            }
        }
    }
    try w.print("  down to {d}  due to some being wholly covered by others\n", .{n});

    bb = boundingBox(circles[0..n]);
    const minx = bb[0];
    const miny = bb[2];
    const scalex = bb[1] - bb[0];
    const scaley = bb[3] - bb[2];
    var circles2: [25]Circle = undefined;
    for (circles[0..n], 0..) |c, idx| circles2[idx] = .{ .x = c.x - minx, .y = c.y - miny, .r = c.r * c.r };

    var pcount: u64 = 0;
    var inside: u64 = 0;
    var last: [32]u8 = undefined;
    var last_len: usize = 0;
    var cur: [32]u8 = undefined;

    while (true) {
        pcount += 1;
        const px = vdc(pcount - 1, 2) * scalex;
        const py = vdc(pcount - 1, 3) * scaley;
        for (circles2[0..n]) |c| {
            const dx = px - c.x;
            const dy = py - c.y;
            if (dx * dx + dy * dy <= c.r) {
                inside += 1;
                break;
            }
        }
        if (pcount % 100000 == 0) {
            const area = (@as(f64, @floatFromInt(inside)) / @as(f64, @floatFromInt(pcount))) * scalex * scaley;
            try w.print("Points: {d:>8}, Area estimate: {s}\n", .{ pcount, fmt(area, &b1) });
            const s = std.fmt.bufPrint(&cur, "{d:.4}", .{area}) catch unreachable;
            if (std.mem.eql(u8, s, last[0..last_len])) break;
            @memcpy(last[0..s.len], s);
            last_len = s.len;
        }
    }

    try w.print("The value has settled to {s}\n", .{last[0..last_len]});
    try w.flush();
}
