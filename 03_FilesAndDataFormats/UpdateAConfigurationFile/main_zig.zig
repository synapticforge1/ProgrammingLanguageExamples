// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_zig/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_zig/ (retries removal: Windows can briefly hold a deleted file).
// The option regex is matched by hand.
const std = @import("std");

const white = " \t\n\x0b\x0c\r";

const Entry = struct {
    text: []const u8, // the line, or the option name
    value: ?[]const u8 = null,
    is_option: bool = false,
    disabled: bool = false,
};

const Match = struct { disabled: bool, name: []const u8, value: ?[]const u8 };

fn isSpace(c: u8) bool {
    return c == ' ' or (c >= 9 and c <= 13);
}

fn isWord(c: u8) bool {
    return std.ascii.isAlphanumeric(c) or c == '_';
}

// the Python regex ^\s*(;*)\s*(\w+)(?:\s+(.+?))?\s*$
fn matchOption(s: []const u8) ?Match {
    const n = s.len;
    var i: usize = 0;
    while (i < n and isSpace(s[i])) i += 1;
    var j = i;
    while (j < n and s[j] == ';') j += 1;
    const disabled = j > i;
    i = j;
    while (i < n and isSpace(s[i])) i += 1;
    var k = i;
    while (k < n and isWord(s[k])) k += 1;
    if (k == i) return null;
    const name = s[i..k];
    if (k == n) return .{ .disabled = disabled, .name = name, .value = null };
    if (!isSpace(s[k])) return null;
    var m = k;
    while (m < n and isSpace(s[m])) m += 1;
    var e = n;
    while (e > m and isSpace(s[e - 1])) e -= 1;
    if (m == e) return .{ .disabled = disabled, .name = name, .value = null };
    return .{ .disabled = disabled, .name = name, .value = s[m..e] };
}

fn optionIndex(contents: *const std.ArrayList(Entry), name: []const u8) ?usize {
    for (contents.items, 0..) |e, i| {
        if (e.is_option and std.mem.eql(u8, e.text, name)) return i;
    }
    return null;
}

fn setOption(alloc: std.mem.Allocator, contents: *std.ArrayList(Entry), name: []const u8, value: ?[]const u8, disabled: bool) !void {
    const upper = try std.ascii.allocUpperString(alloc, name);
    if (optionIndex(contents, upper)) |i| {
        contents.items[i].value = value;
        contents.items[i].disabled = disabled;
    } else {
        try contents.append(alloc, .{ .text = upper, .value = value, .is_option = true, .disabled = disabled });
    }
}

fn parseLine(alloc: std.mem.Allocator, contents: *std.ArrayList(Entry), line: []const u8) !void {
    // keep printable ASCII (and white space) only, like Python's string.printable
    var clean: std.ArrayList(u8) = .empty;
    for (std.mem.trim(u8, line, white)) |c| {
        if ((c >= 32 and c < 127) or (c >= 9 and c <= 13)) try clean.append(alloc, c);
    }
    const s = clean.items;
    if (matchOption(s)) |m| {
        const upper = try std.ascii.allocUpperString(alloc, m.name);
        if (optionIndex(contents, upper) == null) try setOption(alloc, contents, upper, m.value, m.disabled);
    } else if (s.len == 0 or s[0] != ';') {
        try contents.append(alloc, .{ .text = std.mem.trimEnd(u8, line, white) });
    }
}

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
fn removeWork(io: std.Io) !void {
    const cwd = std.Io.Dir.cwd();
    var i: usize = 0;
    while (i < 50) : (i += 1) {
        cwd.deleteTree(io, "work_zig") catch {};
        if (cwd.access(io, "work_zig", .{})) |_| {} else |err| {
            if (err == error.FileNotFound) return;
        }
        std.Io.sleep(io, .fromMilliseconds(20), .awake) catch {};
    }
    try cwd.deleteTree(io, "work_zig");
}

pub fn main(init: std.process.Init) !void {
    const alloc = init.arena.allocator();
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const cwd = std.Io.Dir.cwd();
    try removeWork(init.io);
    cwd.createDir(init.io, "work_zig", .default_dir) catch |err| {
        if (err != error.PathAlreadyExists) return err;
    };
    const source = try cwd.readFileAlloc(init.io, "rsc/config.txt", alloc, .unlimited);
    try cwd.writeFile(init.io, .{ .sub_path = "work_zig/config.txt", .data = source });
    const text = try cwd.readFileAlloc(init.io, "work_zig/config.txt", alloc, .unlimited);
    var contents: std.ArrayList(Entry) = .empty;
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |line| {
        if (lines.peek() == null and line.len == 0) break;
        try parseLine(alloc, &contents, line);
    }
    try setOption(alloc, &contents, "needspeeling", null, true);
    try setOption(alloc, &contents, "seedsremoved", null, false);
    try setOption(alloc, &contents, "numberofbananas", "1024", false);
    try setOption(alloc, &contents, "numberofstrawberries", "62000", false);

    var result: std.ArrayList(u8) = .empty;
    for (contents.items) |e| {
        if (e.is_option) {
            if (e.disabled) try result.appendSlice(alloc, "; ");
            try result.appendSlice(alloc, e.text);
            if (e.value) |v| {
                try result.append(alloc, ' ');
                try result.appendSlice(alloc, v);
            }
        } else try result.appendSlice(alloc, e.text);
        try result.append(alloc, '\n');
    }
    try cwd.writeFile(init.io, .{ .sub_path = "work_zig/config.txt", .data = result.items });
    const back = try cwd.readFileAlloc(init.io, "work_zig/config.txt", alloc, .unlimited);
    try w.writeAll(back);
    try w.flush();
    try removeWork(init.io);
}
