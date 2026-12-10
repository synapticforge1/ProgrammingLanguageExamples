// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Wheel = struct {
    name: u8,
    values: [8]u8,
    len: usize,
    pos: usize,
};

fn find(wheels: []Wheel, name: u8) *Wheel {
    for (wheels) |*w| {
        if (w.name == name) return w;
    }
    unreachable;
}

fn nextFrom(wheels: []Wheel, start: u8) u8 {
    var name = start;
    while (true) {
        const w = find(wheels, name);
        const nxt = w.values[w.pos];
        w.pos = (w.pos + 1) % w.len;
        if (nxt >= '0' and nxt <= '9') return nxt;
        name = nxt;
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const out = &fw.interface;

    const groups = [_][]const u8{
        "A: 1 2 3",
        "A: 1 B 2; B: 3 4",
        "A: 1 D D; D: 6 7 8",
        "A: 1 B C; B: 3 4; C: 5 B",
    };
    for (groups) |group| {
        try out.print("Intersecting Number Wheel group:\n  {s}\n", .{group});
        var wheels: [4]Wheel = undefined;
        var count: usize = 0;
        var parts = std.mem.splitScalar(u8, group, ';');
        while (parts.next()) |part| {
            var toks = std.mem.tokenizeScalar(u8, part, ' ');
            const head = toks.next().?;
            var w = Wheel{ .name = head[0], .values = undefined, .len = 0, .pos = 0 };
            while (toks.next()) |t| {
                w.values[w.len] = t[0];
                w.len += 1;
            }
            wheels[count] = w;
            count += 1;
        }
        try out.print("  Generates:\n   ", .{});
        for (0..20) |_| {
            try out.print(" {c}", .{nextFrom(wheels[0..count], wheels[0].name)});
        }
        try out.print(" ...\n\n", .{});
    }
    try out.flush();
}
