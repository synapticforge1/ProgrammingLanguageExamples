// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const items = [_][]const u8{ "fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit" };

// Returns the chosen item, or "Exit" when stdin ends.
fn menu(w: *std.Io.Writer, r: *std.Io.Reader) ![]const u8 {
    while (true) {
        try w.writeAll("\n   M E N U\n\n");
        for (items, 0..) |item, i| try w.print("{d}: {s}\n", .{ i + 1, item });
        try w.print("\nEnter your choice 1 - {d} : ", .{items.len});
        try w.flush();
        const line = (try r.takeDelimiter('\n')) orelse return "Exit";
        const index = std.fmt.parseInt(usize, std.mem.trim(u8, line, " \t\r\n"), 10) catch continue;
        if (index >= 1 and index <= items.len) return items[index - 1];
    }
}

pub fn main(init: std.process.Init) !void {
    var wbuf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &wbuf);
    const w = &fw.interface;
    var rbuf: [256]u8 = undefined;
    var fr: std.Io.File.Reader = .init(.stdin(), init.io, &rbuf);
    while (true) {
        const choice = try menu(w, &fr.interface);
        if (std.mem.eql(u8, choice, "Exit")) {
            try w.writeAll("\nGoodbye!\n");
            break;
        }
        try w.print("\nYou chose : {s}\n", .{choice});
    }
    try w.flush();
}
