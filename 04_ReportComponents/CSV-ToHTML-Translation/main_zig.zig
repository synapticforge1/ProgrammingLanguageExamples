// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const input =
    "Character,Speech\n" ++
    "The multitude,The messiah! Show us the messiah!\n" ++
    "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n" ++
    "The multitude,Who are you?\n" ++
    "Brians mother,I'm his mother; that's who!\n" ++
    "The multitude,Behold his mother! Behold his mother!";

fn esc(w: *std.Io.Writer, s: []const u8) !void {
    for (s) |c| switch (c) {
        '<' => try w.writeAll("&lt;"),
        '>' => try w.writeAll("&gt;"),
        '&' => try w.writeAll("&amp;"),
        else => try w.writeByte(c),
    };
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    try w.writeAll("<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n");
    var rows = std.mem.splitScalar(u8, input, '\n');
    var rownum: usize = 0;
    while (rows.next()) |line| : (rownum += 1) {
        const tag = if (rownum == 0) "TH" else "TD";
        if (rownum == 1) try w.writeAll("  </THEAD>\n  <TBODY bgcolor=\"orange\">\n");
        try w.writeAll("    <TR>\n");
        var cells = std.mem.splitScalar(u8, line, ',');
        while (cells.next()) |cell| {
            try w.print("      <{s}>", .{tag});
            try esc(w, cell);
            try w.print("</{s}>\n", .{tag});
        }
        try w.writeAll("    </TR>\n");
    }
    try w.writeAll("  </TBODY>\n</TABLE>\n");
    try w.flush();
}
