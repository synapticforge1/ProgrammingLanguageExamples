// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const max_n = 32;

const base_data = [_][]const u8{
    "des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee",
    "dw01 ieee dw01 dware gtech",
    "dw02 ieee dw02 dware",
    "dw03 std synopsys dware dw03 dw02 dw01 ieee gtech",
    "dw04 dw04 ieee dw01 dware gtech",
    "dw05 dw05 ieee dware",
    "dw06 dw06 ieee dware",
    "dw07 ieee dware",
    "dware ieee dware",
    "gtech ieee gtech",
    "ramlib std ieee",
    "std_cell_lib ieee std_cell_lib",
    "synopsys",
};

const Graph = struct {
    names: [max_n][]const u8 = undefined,
    dep: [max_n][max_n]bool = std.mem.zeroes([max_n][max_n]bool),
    n: usize = 0,

    fn node(self: *Graph, s: []const u8) usize {
        for (self.names[0..self.n], 0..) |nm, i| {
            if (std.mem.eql(u8, nm, s)) return i;
        }
        self.names[self.n] = s;
        self.n += 1;
        return self.n - 1;
    }

    fn lessThan(self: *const Graph, a: usize, b: usize) bool {
        return std.mem.lessThan(u8, self.names[a], self.names[b]);
    }
};

// Kahn's algorithm, one dependency level at a time (each level sorted alphabetically).
// Prints the levels when w is not null; returns false when the data cannot be ordered.
fn levels(dw01_extra: []const u8, w: ?*std.Io.Writer) !bool {
    var g: Graph = .{};
    for (base_data) |line| {
        var it = std.mem.tokenizeScalar(u8, line, ' ');
        const lib = g.node(it.next().?);
        while (it.next()) |d| {
            const di = g.node(d);
            if (di != lib) g.dep[lib][di] = true; // ignore self dependencies
        }
        if (std.mem.startsWith(u8, line, "dw01 ") and dw01_extra.len > 0) {
            const di = g.node(dw01_extra);
            g.dep[lib][di] = true;
        }
    }
    var done: [max_n]bool = @splat(false);
    var ndone: usize = 0;
    var level: usize = 0;
    while (ndone < g.n) {
        var ready: [max_n]usize = undefined;
        var nr: usize = 0;
        for (0..g.n) |i| {
            if (done[i]) continue;
            var ok = true;
            for (0..g.n) |j| {
                if (g.dep[i][j] and !done[j]) ok = false;
            }
            if (ok) {
                ready[nr] = i;
                nr += 1;
            }
        }
        if (nr == 0) return false;
        std.mem.sort(usize, ready[0..nr], &g, Graph.lessThan);
        level += 1;
        if (w) |out| {
            try out.print("{d}:", .{level});
            for (ready[0..nr]) |r| try out.print(" {s}", .{g.names[r]});
            try out.writeAll("\n");
        }
        for (ready[0..nr]) |r| done[r] = true;
        ndone += nr;
    }
    return true;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    try w.writeAll("Compile order, one dependency level per line:\n");
    _ = try levels("", w);
    try w.writeAll("\nWith dw04 added to the dependencies of dw01:\n");
    if (try levels("dw04", null)) {
        try w.writeAll("orderable\n");
    } else {
        try w.writeAll("unorderable: dependency cycle detected\n");
    }
    try w.flush();
}
