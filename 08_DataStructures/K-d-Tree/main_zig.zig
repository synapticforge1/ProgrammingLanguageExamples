// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer, no std.time, no ArrayList.init). See ATTRIBUTION.md.
// The RC solution's structure is kept (Point, KDTreeNode, findNearestNeighbor); the tree is built by sorting at each level and the
// search is Moore's table 6.4, as in main_py.py, so that the visited-node count is the same in every language
// (the RC search counts nodes differently). Coordinates are f64 and the random points come from a fixed minstd generator.
const std = @import("std");
const Allocator = std.mem.Allocator;

const Point = struct {
    coords: [3]f64,
    k: usize,

    const Self = @This();

    fn init(k: usize, c: []const f64) Self {
        var p = Self{ .coords = .{ 0, 0, 0 }, .k = k };
        for (c, 0..) |v, i| p.coords[i] = v;
        return p;
    }

    /// Square of the euclidean distance.
    fn sqd(self: Self, q: Self) f64 {
        var sum: f64 = 0;
        for (0..self.k) |i| {
            const d = self.coords[i] - q.coords[i];
            sum += d * d;
        }
        return sum;
    }

    fn write(self: Self, w: *std.Io.Writer, label: []const u8) !void {
        try w.print("{s}[", .{label});
        for (0..self.k) |i| {
            if (i > 0) try w.writeAll(", ");
            try w.print("{d:.6}", .{self.coords[i]});
        }
        try w.writeAll("]\n");
    }
};

const KDTreeNode = struct {
    point: Point,
    dim: usize,
    left: ?*KDTreeNode,
    right: ?*KDTreeNode,

    const Self = @This();

    fn lessThan(dim: usize, a: Point, b: Point) bool {
        return a.coords[dim] < b.coords[dim];
    }

    /// Create a new KDTreeNode around the `dim`th dimension.
    pub fn init(allocator: Allocator, points: []Point, dim: usize) !?*Self {
        if (points.len == 0) return null;
        // Pivot choosing procedure: find the median, then the largest index of points with the median value.
        std.mem.sort(Point, points, dim, lessThan);
        var m = points.len / 2;
        const d = points[m];
        while (m + 1 < points.len and points[m + 1].coords[dim] == d.coords[dim]) m += 1;
        const next = (dim + 1) % d.k;
        const node = try allocator.create(Self);
        node.* = Self{
            .point = d,
            .dim = dim,
            .left = try Self.init(allocator, points[0..m], next),
            .right = try Self.init(allocator, points[m + 1 ..], next),
        };
        return node;
    }
};

const Result = struct {
    nearest: Point,
    dist_sqd: f64,
    n_visited: usize,
};

/// Moore's table 6.4, with a count of the nodes visited.
fn nn(kd: ?*const KDTreeNode, target: Point, max_dist_sqd: f64) Result {
    const node = kd orelse return Result{ .nearest = target, .dist_sqd = std.math.inf(f64), .n_visited = 0 };
    const s = node.dim;
    const pivot = node.point;
    var nearer = node.right;
    var further = node.left;
    if (target.coords[s] <= pivot.coords[s]) {
        nearer = node.left;
        further = node.right;
    }
    var r = nn(nearer, target, max_dist_sqd);
    var n_visited: usize = 1 + r.n_visited;

    var m = max_dist_sqd;
    if (r.dist_sqd < m) m = r.dist_sqd;
    var d = pivot.coords[s] - target.coords[s];
    d *= d;
    if (d > m) {
        r.n_visited = n_visited;
        return r;
    }
    d = pivot.sqd(target);
    if (d < r.dist_sqd) {
        r.nearest = pivot;
        r.dist_sqd = d;
        m = d;
    }
    const t = nn(further, target, m);
    n_visited += t.n_visited;
    if (t.dist_sqd < r.dist_sqd) {
        r.nearest = t.nearest;
        r.dist_sqd = t.dist_sqd;
    }
    r.n_visited = n_visited;
    return r;
}

fn showNearest(w: *std.Io.Writer, heading: []const u8, tree: ?*const KDTreeNode, p: Point) !void {
    const r = nn(tree, p, std.math.inf(f64));
    try w.print("{s}:\n", .{heading});
    try p.write(w, "Point:            ");
    try r.nearest.write(w, "Nearest neighbor: ");
    try w.print("Distance:         {d:.6}\n", .{@sqrt(r.dist_sqd)});
    try w.print("Nodes visited:    {d}\n\n", .{r.n_visited});
}

// minstd generator (start 1), so every language gets the same points.
var state: u64 = 1;

fn randomValue() f64 {
    state = state * 48271 % 2147483647;
    return @as(f64, @floatFromInt(state)) / 2147483647.0;
}

fn randomPoint() Point {
    const x = randomValue();
    const y = randomValue();
    const z = randomValue();
    return Point.init(3, &.{ x, y, z });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const allocator = init.arena.allocator();

    // Wikipedia example data
    var wp_points = [_]Point{
        Point.init(2, &.{ 2, 3 }),
        Point.init(2, &.{ 5, 4 }),
        Point.init(2, &.{ 9, 6 }),
        Point.init(2, &.{ 4, 7 }),
        Point.init(2, &.{ 8, 1 }),
        Point.init(2, &.{ 7, 2 }),
    };
    const wp_tree = try KDTreeNode.init(allocator, &wp_points, 0);
    try showNearest(w, "Wikipedia example data", wp_tree, Point.init(2, &.{ 9, 2 }));

    // 1000 random 3D points
    var random_points: [1000]Point = undefined;
    for (&random_points) |*p| p.* = randomPoint();
    const random_tree = try KDTreeNode.init(allocator, &random_points, 0);
    try showNearest(w, "k-d tree with 1000 random 3D points", random_tree, randomPoint());

    try w.flush();
}
