// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Entry = struct {
    key: []const u8, // the word's letters in sorted order
    word: []const u8,
    idx: usize, // position in the file, so words of one group stay in file order
};

fn lessThan(_: void, a: Entry, b: Entry) bool {
    const o = std.mem.order(u8, a.key, b.key);
    if (o != .eq) return o == .lt;
    return a.idx < b.idx;
}

fn deranged(a: []const u8, b: []const u8) bool {
    if (a.len != b.len) return false;
    for (a, b) |x, y| {
        if (x == y) return false;
    }
    return true;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const arena = init.arena.allocator();

    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/unixdict.txt", arena, .limited(1 << 24));

    var entries: std.ArrayList(Entry) = .empty;
    var it = std.mem.tokenizeAny(u8, text, " \t\r\n");
    var idx: usize = 0;
    while (it.next()) |word| : (idx += 1) {
        const key = try arena.dupe(u8, word);
        std.mem.sort(u8, key, {}, std.sort.asc(u8));
        try entries.append(arena, .{ .key = key, .word = word, .idx = idx });
    }
    std.mem.sort(Entry, entries.items, {}, lessThan);

    // Each run of equal keys is a group of anagrams, in file order.
    var best_len: usize = 0;
    var w1: []const u8 = "";
    var w2: []const u8 = "";
    const items = entries.items;
    var start: usize = 0;
    while (start < items.len) {
        var end = start + 1;
        while (end < items.len and std.mem.eql(u8, items[end].key, items[start].key)) end += 1;
        var j = start + 1;
        while (j < end) : (j += 1) {
            if (items[j].word.len <= best_len) continue;
            var i = start;
            while (i < j) : (i += 1) {
                if (deranged(items[j].word, items[i].word)) {
                    best_len = items[j].word.len;
                    w1 = items[i].word;
                    w2 = items[j].word;
                    break;
                }
            }
        }
        start = end;
    }
    try w.print("{s} {s}\n", .{ w1, w2 });
    try w.flush();
}
