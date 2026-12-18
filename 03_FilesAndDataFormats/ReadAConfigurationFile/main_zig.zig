// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// An ordered map of printable values, like the Python dict: a key keeps the position it first got.
const Entry = struct { key: []const u8, value: []const u8 };

fn put(list: *std.ArrayList(Entry), gpa: std.mem.Allocator, key: []const u8, value: []const u8) !void {
    for (list.items) |*e| {
        if (std.mem.eql(u8, e.key, key)) {
            e.value = value;
            return;
        }
    }
    try list.append(gpa, .{ .key = key, .value = value });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.arena.allocator();

    const cwd = std.Io.Dir.cwd();
    const text = try cwd.readFileAlloc(init.io, "rsc/rosetta.conf", gpa, .limited(1 << 20));

    var list: std.ArrayList(Entry) = .empty;
    try put(&list, gpa, "Needs Peeling", "true");

    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \t\r");
        if (line.len == 0 or line[0] == '#' or line[0] == ';') continue;

        const space = std.mem.indexOfScalar(u8, line, ' ');
        const key = if (space) |i| line[0..i] else line;
        const value = if (space) |i| line[i + 1 ..] else "";
        if (std.mem.eql(u8, key, "FULLNAME")) {
            try put(&list, gpa, "Full Name", value);
        } else if (std.mem.eql(u8, key, "FAVOURITEFRUIT")) {
            try put(&list, gpa, "Favorite Fruit", value);
        } else if (std.mem.eql(u8, key, "NEEDSPEELING")) {
            try put(&list, gpa, "Needs Peeling", value);
        } else if (std.mem.eql(u8, key, "SEEDSREMOVED")) {
            try put(&list, gpa, "Seeds Removed", value);
        } else if (std.mem.eql(u8, key, "OTHERFAMILY")) {
            var out: std.ArrayList(u8) = .empty;
            try out.append(gpa, '[');
            var parts = std.mem.splitScalar(u8, value, ',');
            var first = true;
            while (parts.next()) |p| {
                if (!first) try out.appendSlice(gpa, ", ");
                first = false;
                try out.append(gpa, '\'');
                try out.appendSlice(gpa, std.mem.trim(u8, p, " \t"));
                try out.append(gpa, '\'');
            }
            try out.append(gpa, ']');
            try put(&list, gpa, "Other Family", out.items);
        } else {
            try w.print("Encountered unexpected key {s}={s}\n", .{ key, value });
        }
    }

    for (list.items) |e| try w.print("{s}:\n{s}\n\n", .{ e.key, e.value });
    try w.flush();
}
