// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const letters = "ndeokgelw";
    const central = letters[4];
    var max_count: [26]u8 = @splat(0);
    for (letters) |c| max_count[c - 'a'] += 1;

    const data = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/unixdict.txt", gpa, .limited(1 << 20));
    defer gpa.free(data);

    var found: std.ArrayList([]const u8) = .empty;
    defer found.deinit(gpa);

    var lines = std.mem.tokenizeAny(u8, data, "\r\n \t");
    while (lines.next()) |word| {
        if (word.len < 3 or word.len > 9) continue;
        var count: [26]u8 = @splat(0);
        var ok = true;
        var has_central = false;
        for (word) |c| {
            if (c < 'a' or c > 'z') {
                ok = false;
                break;
            }
            count[c - 'a'] += 1;
            if (count[c - 'a'] > max_count[c - 'a']) {
                ok = false;
                break;
            }
            if (c == central) has_central = true;
        }
        if (ok and has_central) try found.append(gpa, word);
    }
    try w.print("Found {d} words:\n", .{found.items.len});
    for (found.items) |word| try w.print("{s}\n", .{word});
    try w.flush();
}
