// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Stack = struct {
    items: std.ArrayList(i32) = .empty,

    fn push(self: *Stack, gpa: std.mem.Allocator, x: i32) !void {
        try self.items.append(gpa, x);
    }

    fn pop(self: *Stack) i32 {
        return self.items.pop().?;
    }

    fn empty(self: *const Stack) bool {
        return self.items.items.len == 0;
    }
};

fn tf(b: bool) []const u8 {
    return if (b) "true" else "false";
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    var s: Stack = .{};
    defer s.items.deinit(gpa);
    try w.print("empty: {s}\n", .{tf(s.empty())});
    var i: i32 = 1;
    while (i <= 3) : (i += 1) {
        try s.push(gpa, i);
        try w.print("push {d}\n", .{i});
    }
    try w.print("empty: {s}\n", .{tf(s.empty())});
    while (!s.empty()) {
        try w.print("pop {d}\n", .{s.pop()});
    }
    try w.print("empty: {s}\n", .{tf(s.empty())});
    try w.flush();
}
