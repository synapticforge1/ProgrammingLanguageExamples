// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no run-time reflection: a comptime loop over the declarations of Example matches the run-time name.
const std = @import("std");

const Example = struct {
    pub fn foo(x: i32) i32 {
        return 42 + x;
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const name: []const u8 = "foo";
    inline for (comptime std.meta.declarations(Example)) |decl_name| {
        if (std.mem.eql(u8, decl_name, name)) {
            try w.print("{d}\n", .{@field(Example, decl_name)(5)});
        }
    }
    try w.flush();
}
