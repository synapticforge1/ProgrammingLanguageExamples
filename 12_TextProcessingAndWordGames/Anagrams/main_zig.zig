// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const alloc = init.arena.allocator();

    const text = std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/unixdict.txt", alloc, .limited(1 << 24)) catch {
        try w.writeAll("Error: Could not find the file at rsc/unixdict.txt\n");
        try w.flush();
        return;
    };

    // key (sorted letters) -> index into groups; groups keep first-seen order, so the output is deterministic
    var index = std.StringHashMap(usize).init(alloc);
    var groups: std.ArrayList(std.ArrayList([]const u8)) = .empty;
    var count: usize = 0;
    var it = std.mem.tokenizeAny(u8, text, "\r\n");
    while (it.next()) |word| {
        const key = try alloc.dupe(u8, word);
        std.mem.sort(u8, key, {}, std.sort.asc(u8));
        const gop = try index.getOrPut(key);
        if (!gop.found_existing) {
            gop.value_ptr.* = groups.items.len;
            try groups.append(alloc, .empty);
        }
        const g = &groups.items[gop.value_ptr.*];
        try g.append(alloc, word);
        if (g.items.len > count) count = g.items.len;
    }
    for (groups.items) |g| {
        if (g.items.len < count) continue;
        try w.writeAll("[");
        for (g.items, 0..) |word, i| {
            if (i > 0) try w.writeAll(", ");
            try w.print("'{s}'", .{word});
        }
        try w.writeAll("]\n");
    }
    try w.flush();
}
