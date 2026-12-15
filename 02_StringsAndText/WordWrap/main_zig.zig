// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn wrap(w: *std.Io.Writer, text: []const u8, line_width: usize) !void {
    var it = std.mem.splitScalar(u8, text, ' ');
    const first = it.next().?;
    try w.writeAll(first);
    var space_left: usize = line_width - first.len;
    while (it.next()) |word| {
        if (word.len + 1 > space_left) {
            try w.writeAll("\n");
            try w.writeAll(word);
            space_left = line_width - word.len;
        } else {
            try w.writeAll(" ");
            try w.writeAll(word);
            space_left -= 1 + word.len;
        }
    }
    try w.writeAll("\n");
}

const txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour.";

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try wrap(w, txt, 75);
    try w.writeAll("\n");
    try wrap(w, txt, 45);
    try w.writeAll("\n");
    try wrap(w, txt, 85);
    try w.flush();
}
