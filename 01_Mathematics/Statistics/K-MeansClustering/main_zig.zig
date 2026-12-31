// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
const std = @import("std");

var state: i64 = 1;

fn nextState() i64 {
    state = @rem(state * 48271, 2147483647);
    return state;
}

fn randFloat() f64 {
    return @as(f64, @floatFromInt(nextState())) / 2147483647.0;
}

fn randInt(n: usize) usize {
    return @as(usize, @intCast(nextState())) % n;
}

fn gauss(mean: f64, deviation: f64) f64 {
    var total: i64 = 0;
    for (0..12) |_| total += nextState();
    return mean + deviation * (@as(f64, @floatFromInt(total)) / 2147483647.0 - 6.0);
}

fn toGrid(v: f64) f64 {
    return @floor(v * 16.0 + 0.5) / 16.0;
}

const R2 = struct { x: f64 = 0, y: f64 = 0 };

const R2C = struct {
    p: R2,
    c: usize, // cluster number
};

const Nearest = struct { i: usize, d: f64 };

/// The index of the nearest mean to a given point, and the distance to it.
fn nearest(p: R2, mean: []const R2) Nearest {
    var min: Nearest = .{ .i = 0, .d = std.math.hypot(p.x - mean[0].x, p.y - mean[0].y) };
    for (mean[1..], 1..) |m, i| {
        const d = std.math.hypot(p.x - m.x, p.y - m.y);
        if (d < min.d) min = .{ .i = i, .d = d };
    }
    return min;
}

/// The ++ part: generates the initial means for the k-means algorithm.
fn kmppSeeds(gpa: std.mem.Allocator, s: []R2, data: []const R2C) !void {
    s[0] = data[randInt(data.len)].p;
    const d2 = try gpa.alloc(f64, data.len);
    defer gpa.free(d2);
    for (1..s.len) |i| {
        var sum: f64 = 0;
        for (data, d2) |p, *d| {
            const d_min = nearest(p.p, s[0..i]).d;
            d.* = d_min * d_min;
            sum += d.*;
        }
        const target = randFloat() * sum;
        var j: usize = 0;
        sum = d2[0];
        while (sum < target) {
            j += 1;
            sum += d2[j];
        }
        s[i] = data[j].p;
    }
}

/// The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.
fn centroids(mean: []R2, len: []usize, data: []const R2C) void {
    @memset(mean, .{});
    @memset(len, 0);
    for (data) |p| {
        mean[p.c].x += p.p.x;
        mean[p.c].y += p.p.y;
        len[p.c] += 1;
    }
    for (mean, len) |*m, n| {
        if (n == 0) continue;
        m.x /= @floatFromInt(n);
        m.y /= @floatFromInt(n);
    }
}

/// Lloyd's algorithm; `mean` holds the seeds at the start and the centroids at the end.
fn kMeans(data: []R2C, mean: []R2, len: []usize) void {
    for (data) |*p| p.c = nearest(p.p, mean).i;
    while (true) {
        centroids(mean, len, data);
        var changes: usize = 0;
        for (data) |*p| {
            const c_min = nearest(p.p, mean).i;
            if (c_min != p.c) {
                changes += 1;
                p.c = c_min;
            }
        }
        if (changes == 0) return;
    }
}

const k = 6;
const n_points = 30000;
const x_box = 300;
const y_box = 200;
const stdv = 30;
const width = x_box + 2 * stdv;
const height = y_box + 2 * stdv;

/// k origin points are picked in a box; the data are normally distributed around them.
fn genECData(orig: []R2, data: []R2C) void {
    var n: usize = 0;
    for (orig, 0..) |*o, i| {
        o.x = randFloat() * x_box;
        o.y = randFloat() * y_box;
        for (0..n_points / k) |_| {
            const x = toGrid(gauss(o.x, stdv));
            const y = toGrid(gauss(o.y, stdv));
            data[n] = .{ .p = .{ .x = x, .y = y }, .c = i };
            n += 1;
        }
    }
}

fn vis(init: std.process.Init, w: *std.Io.Writer, data: []const R2C, name: []const u8) !void {
    var colors: [k][3]usize = undefined;
    for (&colors) |*c| {
        for (c) |*v| v.* = randInt(10);
    }
    const im = try init.gpa.alloc([3]usize, width * height);
    defer init.gpa.free(im);
    @memset(im, .{ 9, 9, 9 });
    for (data) |p| {
        const imx = @as(i64, @intFromFloat(@floor(p.p.x))) + stdv;
        const imy = @as(i64, @intFromFloat(@floor(y_box - p.p.y))) + stdv;
        if (imx >= 0 and imx < width and imy >= 0 and imy < height)
            im[@intCast(imy * width + imx)] = colors[p.c];
    }

    const file = try std.Io.Dir.cwd().createFile(init.io, name, .{});
    defer file.close(init.io);
    var buf: [4096]u8 = undefined;
    var fw = file.writer(init.io, &buf);
    const f = &fw.interface;
    try f.print("P3\n{d} {d}\n9\n", .{ width, height });
    var checksum: usize = 0;
    for (im, 1..) |c, i| {
        const sep: u8 = if (i % width == 0) '\n' else ' ';
        try f.print("{d} {d} {d}{c}", .{ c[0], c[1], c[2], sep });
        for (c) |v| checksum = (checksum * 31 + v) % 1000003;
    }
    try f.flush();
    try w.print("Wrote {s}: {d}x{d}, checksum {d}\n", .{ name, width, height, checksum });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var origin: [k]R2 = undefined;
    const data = try init.gpa.alloc(R2C, n_points);
    defer init.gpa.free(data);
    genECData(&origin, data);
    try vis(init, w, data, "origin.ppm");
    try w.writeAll("\nData set origins:\n    x      y\n");
    for (origin) |o| try w.print("{d:5.1}  {d:5.1}\n", .{ o.x, o.y });

    // K-means++
    var cent: [k]R2 = undefined;
    var len: [k]usize = undefined;
    try kmppSeeds(init.gpa, &cent, data);
    kMeans(data, &cent, &len);

    try w.writeAll("\nCluster centroids, mean distance from centroid, number of points:\n");
    try w.writeAll("    x      y  distance  points\n");
    var dist: [k]f64 = @splat(0);
    for (data) |p| dist[p.c] += std.math.hypot(p.p.x - cent[p.c].x, p.p.y - cent[p.c].y);
    for (cent, len, dist) |c, n, d| {
        const mean = if (n == 0) 0 else d / @as(f64, @floatFromInt(n));
        try w.print("{d:5.1}  {d:5.1}  {d:8.1}  {d:6}\n", .{ c.x, c.y, mean, n });
    }
    try w.writeAll("\n");
    try vis(init, w, data, "clusters.ppm");
    try w.flush();
}
