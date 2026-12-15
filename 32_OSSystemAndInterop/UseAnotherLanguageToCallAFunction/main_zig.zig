// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
const std = @import("std");

fn query(data: [*]u8, length: *usize) c_int {
    const message = "Here am I";
    if (message.len > length.*) return 0;
    @memcpy(data[0..message.len], message);
    length.* = message.len;
    return 1;
}

pub fn main(init: std.process.Init) !void {
    var rbuf: [64]u8 = undefined;
    var fr: std.Io.File.Reader = .init(.stdin(), init.io, &rbuf);
    const line = (try fr.interface.takeDelimiter('\n')) orelse return;
    var size = std.fmt.parseInt(usize, std.mem.trim(u8, line, " \r\n"), 10) catch return;
    var buffer: [1024]u8 = undefined;
    if (size > buffer.len) size = buffer.len;
    if (query(&buffer, &size) != 0) {
        var buf: [256]u8 = undefined;
        var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
        const w = &fw.interface;
        try w.print("{s}\n", .{buffer[0..size]});
        try w.flush();
    }
}
