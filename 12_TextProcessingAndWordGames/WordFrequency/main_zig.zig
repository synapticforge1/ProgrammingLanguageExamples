// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Entry = struct { word: []const u8, count: usize, first: usize };

fn lessThan(_: void, a: Entry, b: Entry) bool {
    if (a.count != b.count) return a.count > b.count;
    return a.first < b.first; // ties keep first-seen order, like Python's Counter
}

// Like Python's \w for this text: letters, digits and '_' (Latin-1 and Latin Extended-A letters, vulgar fractions).
fn isWord(c: u21) bool {
    if (c < 0x80) return (c >= '0' and c <= '9') or (c >= 'a' and c <= 'z') or (c >= 'A' and c <= 'Z') or c == '_';
    if (c == 0xAA or c == 0xB5 or c == 0xBA or c == 0xB2 or c == 0xB3 or c == 0xB9 or (c >= 0xBC and c <= 0xBE)) return true;
    return (c >= 0xC0 and c <= 0xFF and c != 0xD7 and c != 0xF7) or (c >= 0x100 and c <= 0x17F);
}

fn toLower(c: u21) u21 {
    if (c >= 'A' and c <= 'Z') return c + 32;
    if (c == 0x152) return 0x153;
    if (c >= 0xC0 and c <= 0xDE and c != 0xD7) return c + 32;
    return c;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const alloc = init.arena.allocator();

    const text = std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/les_mis_135-0.txt", alloc, .limited(1 << 26)) catch {
        try w.writeAll("Error: Could not find the file at rsc/les_mis_135-0.txt\n");
        try w.flush();
        return;
    };

    var index = std.StringHashMap(usize).init(alloc);
    var entries: std.ArrayList(Entry) = .empty;
    var word: std.ArrayList(u8) = .empty;
    var i: usize = 0;
    while (i <= text.len) {
        var is_w = false;
        var cp: u21 = 0;
        if (i < text.len) {
            const lead = text[i];
            var extra: usize = 0;
            if (lead >= 0xF0) extra = 3 else if (lead >= 0xE0) extra = 2 else if (lead >= 0xC0) extra = 1;
            var c: u32 = lead;
            if (extra > 0) {
                c &= @as(u32, 0x3F) >> @intCast(extra);
                var k: usize = 1;
                while (k <= extra and i + k < text.len) : (k += 1) c = (c << 6) | (text[i + k] & 0x3F);
            }
            i += extra + 1;
            cp = @intCast(c);
            is_w = isWord(cp);
        } else {
            i += 1; // end of text flushes the last word
        }
        if (is_w) {
            var enc: [4]u8 = undefined;
            const n = try std.unicode.utf8Encode(toLower(cp), &enc);
            try word.appendSlice(alloc, enc[0..n]);
        } else if (word.items.len > 0) {
            const gop = try index.getOrPut(word.items);
            if (gop.found_existing) {
                entries.items[gop.value_ptr.*].count += 1;
            } else {
                const copy = try alloc.dupe(u8, word.items);
                gop.key_ptr.* = copy;
                gop.value_ptr.* = entries.items.len;
                try entries.append(alloc, .{ .word = copy, .count = 1, .first = entries.items.len });
            }
            word.clearRetainingCapacity();
        }
    }

    std.mem.sort(Entry, entries.items, {}, lessThan);
    try w.print("{s:>10} {s:>6}\n", .{ "WORD", "COUNT" });
    for (entries.items[0..@min(10, entries.items.len)]) |e| {
        try w.print("{s:>10} {d:>6}\n", .{ e.word, e.count });
    }
    try w.flush();
}
