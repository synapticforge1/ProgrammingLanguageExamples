// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Entry = struct { word: []const u8, n: usize };

// Returns n when every character of the word is used exactly n times, else 0
fn isogramLevel(word: []const u8) usize {
    var counts: [256]usize = @splat(0);
    for (word) |c| counts[std.ascii.toLower(c)] += 1;
    var n: usize = 0;
    for (counts) |c| {
        if (c == 0) continue;
        if (n == 0) n = c else if (c != n) return 0;
    }
    return n;
}

// Largest n first, then longest word first, then alphabetical
fn lessThan(_: void, a: Entry, b: Entry) bool {
    if (a.n != b.n) return a.n > b.n;
    if (a.word.len != b.word.len) return a.word.len > b.word.len;
    return std.mem.lessThan(u8, a.word, b.word);
}

fn printList(w: *std.Io.Writer, items: []const Entry) !void {
    try w.writeAll("[");
    for (items, 0..) |e, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("'{s}'", .{e.word});
    }
    try w.writeAll("]\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const text = std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/unixdict.txt", gpa, .limited(1 << 24)) catch {
        try w.writeAll("Error: Could not find the file at rsc/unixdict.txt\n");
        try w.flush();
        return;
    };
    defer gpa.free(text);

    const min_chars = 10;
    var list: std.ArrayList(Entry) = .empty;
    defer list.deinit(gpa);
    var it = std.mem.tokenizeAny(u8, text, " \t\r\n");
    while (it.next()) |word| {
        const n = isogramLevel(word);
        // n-isograms with n > 1, and heterograms (n = 1) with more than min_chars characters
        if (n > 1 or (n == 1 and word.len > min_chars)) try list.append(gpa, .{ .word = word, .n = n });
    }
    std.mem.sort(Entry, list.items, {}, lessThan);

    // One line per n, from the largest n down
    var i: usize = 0;
    while (i < list.items.len and list.items[i].n > 1) {
        var j = i;
        while (j < list.items.len and list.items[j].n == list.items[i].n) j += 1;
        try w.print("({d}) {d}-isograms: ", .{ j - i, list.items[i].n });
        try printList(w, list.items[i..j]);
        i = j;
    }
    try w.print("\n({d}) heterograms with more than {d} chars:\n", .{ list.items.len - i, min_chars });
    try printList(w, list.items[i..]);
    try w.flush();
}
