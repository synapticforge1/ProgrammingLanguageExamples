// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no objects or method-missing hook: an "object" is a table of names and functions, and call() answers a name not in it.
const std = @import("std");

const Method = struct { name: []const u8, run: *const fn (*std.Io.Writer) anyerror!void };

fn foo(w: *std.Io.Writer) !void {
    try w.print("this is foo\n", .{});
}
fn bar(w: *std.Io.Writer) !void {
    try w.print("this is bar\n", .{});
}

const example = [_]Method{
    .{ .name = "foo", .run = &foo },
    .{ .name = "bar", .run = &bar },
};

fn call(w: *std.Io.Writer, name: []const u8, args: []const []const u8) !void {
    for (example) |m| {
        if (std.mem.eql(u8, m.name, name)) return m.run(w);
    }
    try w.print("tried to handle unknown method {s}\n", .{name});
    if (args.len != 0) {
        try w.print("it had arguments: (", .{});
        for (args, 0..) |a, i| try w.print("{s}'{s}'", .{ if (i != 0) ", " else "", a });
        try w.print("{s})\n", .{if (args.len == 1) "," else ""});
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try call(w, "foo", &.{});
    try call(w, "bar", &.{});
    try call(w, "grill", &.{});
    try call(w, "ding", &.{"dong"});
    try w.flush();
}
