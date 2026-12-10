// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const local_path = "rsc/unixdict.txt";

fn textChar(c: u8) u8 {
    return switch (c) {
        'a', 'b', 'c' => '2',
        'd', 'e', 'f' => '3',
        'g', 'h', 'i' => '4',
        'j', 'k', 'l' => '5',
        'm', 'n', 'o' => '6',
        'p', 'q', 'r', 's' => '7',
        't', 'u', 'v' => '8',
        'w', 'x', 'y', 'z' => '9',
        else => 0,
    };
}

// the digit text of a word, or null when it has a character outside a-z
fn textString(word: []const u8, buf: []u8) ?[]const u8 {
    if (word.len > buf.len) return null;
    for (word, 0..) |c, i| {
        const d = textChar(c);
        if (d == 0) return null;
        buf[i] = d;
    }
    return buf[0..word.len];
}

const Entry = struct {
    text: []const u8,
    word: []const u8,
    index: usize,
};

fn lessThan(_: void, a: Entry, b: Entry) bool {
    const o = std.mem.order(u8, a.text, b.text);
    if (o != .eq) return o == .lt;
    return a.index < b.index;
}

fn groupEnd(entries: []const Entry, start: usize) usize {
    var j = start;
    while (j < entries.len and std.mem.eql(u8, entries[j].text, entries[start].text)) j += 1;
    return j;
}

fn findGroup(entries: []const Entry, text: []const u8) ?usize {
    for (entries, 0..) |e, i| {
        if (std.mem.eql(u8, e.text, text)) return i;
    }
    return null;
}

fn printGroup(w: *std.Io.Writer, entries: []const Entry, start: usize) !void {
    const end = groupEnd(entries, start);
    for (entries[start..end], 0..) |e, i| {
        if (i > 0) try w.writeAll(", ");
        try w.writeAll(e.word);
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const text = std.Io.Dir.cwd().readFileAlloc(init.io, local_path, gpa, .limited(1 << 24)) catch {
        try w.print("Error: The file '{s}' was not found.\n", .{local_path});
        try w.flush();
        return;
    };
    defer gpa.free(text);
    for (text) |*c| c.* = std.ascii.toLower(c.*);

    var entries: std.ArrayList(Entry) = .empty;
    defer entries.deinit(gpa);
    var arena_state = std.heap.ArenaAllocator.init(gpa);
    defer arena_state.deinit();
    const arena = arena_state.allocator();

    var total: usize = 0;
    var reject: usize = 0;
    var it = std.mem.tokenizeAny(u8, text, " \t\r\n");
    while (it.next()) |word| {
        total += 1;
        const tmp = try arena.alloc(u8, word.len);
        if (textString(word, tmp)) |t| {
            try entries.append(gpa, .{ .text = t, .word = word, .index = entries.items.len });
        } else {
            reject += 1;
        }
    }
    std.mem.sort(Entry, entries.items, {}, lessThan);
    const es = entries.items;

    var combos: usize = 0;
    var textonyms: usize = 0;
    var most: usize = 0;
    var i: usize = 0;
    while (i < es.len) {
        const j = groupEnd(es, i);
        combos += 1;
        if (j - i > 1) textonyms += 1;
        if (j - i > most) most = j - i;
        i = j;
    }

    try w.print("Read {d} words from '{s}'\n", .{ total, local_path });
    try w.print("\nThere are {d} words in {s} which can be represented by the Textonyms mapping.\n", .{ total - reject, local_path });
    try w.print("They require {d} digit combinations to represent them.\n", .{combos});
    try w.print("{d} digit combinations represent Textonyms.\n", .{textonyms});
    try w.print("\nThe numbers mapping to the most words map to {d} words each:\n", .{most});
    i = 0;
    while (i < es.len) {
        const j = groupEnd(es, i);
        if (j - i == most) {
            try w.print("  {s} maps to: ", .{es[i].text});
            try printGroup(w, es, i);
            try w.writeAll("\n");
        }
        i = j;
    }

    // Interactive conversions: fixed moves instead of stdin, so the output is deterministic
    const script = [_][]const u8{ "269", "paw", "home", "12", "9999999999", "" };
    for (script) |inp| {
        try w.print("\nType a number or a word to get the translation and textonyms: {s}\n", .{inp});
        if (inp.len == 0) {
            try w.writeAll("Thank you\n");
            break;
        }
        var digits = true;
        var letters = true;
        for (inp) |c| {
            if (c < '2' or c > '9') digits = false;
            if (textChar(c) == 0) letters = false;
        }
        if (digits) {
            if (findGroup(es, inp)) |g| {
                try w.print("  Number {s} has the following textonyms in the dictionary: ", .{inp});
                try printGroup(w, es, g);
                try w.writeAll("\n");
            } else {
                try w.print("  Number {s} has no textonyms in the dictionary.\n", .{inp});
            }
        } else if (letters) {
            var nb: [64]u8 = undefined;
            const num = textString(inp, &nb).?;
            const g = findGroup(es, num);
            var in_dict = false;
            if (g) |gi| {
                for (es[gi..groupEnd(es, gi)]) |e| {
                    if (std.mem.eql(u8, e.word, inp)) in_dict = true;
                }
            }
            try w.print("  Word {s} is{s} in the dictionary and is number {s} with textonyms: ", .{ inp, if (in_dict) "" else "n't", num });
            if (g) |gi| try printGroup(w, es, gi);
            try w.writeAll("\n");
        } else {
            try w.print("  I don't understand '{s}'\n", .{inp});
        }
    }
    try w.flush();
}
