// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn isOrdered(w: []const u8) bool {
    var i: usize = 1;
    while (i < w.len) : (i += 1) {
        if (w[i - 1] > w[i]) return false;
    }
    return true;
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

    var max_len: usize = 0;
    var res: std.ArrayList([]const u8) = .empty;
    defer res.deinit(gpa);
    var it = std.mem.tokenizeAny(u8, text, " \t\r\n");
    while (it.next()) |word| {
        if (!isOrdered(word)) continue;
        if (word.len > max_len) {
            max_len = word.len;
            res.clearRetainingCapacity();
        }
        if (word.len == max_len) try res.append(gpa, word);
    }
    for (res.items) |r| try w.print("{s}\n", .{r});
    try w.flush();
}
