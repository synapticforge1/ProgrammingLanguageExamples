// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to print a listing. See ATTRIBUTION.md.
const std = @import("std");

// The names below follow the RC page: namespace_name, TypeName, global_var, const_name, functionName.
const namespace_name = std; // a namespace (a file or struct of declarations) is snake_case
const const_name = 1390000;
var global_var: i32 = 4;

const StructName = struct {
    field: i32,
    fn methodName(self: StructName) i32 {
        return self.field;
    }
};

fn functionName(param_name: StructName) i32 {
    return param_name.methodName();
}

// A function that returns a type is named like a type.
fn ShortList(comptime T: type, comptime n: usize) type {
    return struct {
        field_name: [n]T,
    };
}

fn line(w: anytype, kind: []const u8, rule: []const u8) !void {
    try w.print("{s}: {s}\n", .{ kind, rule });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const planets = ShortList(u8, 4){ .field_name = .{ 1, 2, 3, 4 } };
    try w.print("Naming conventions: Zig\n", .{});
    try line(w, "module", "snake_case for a namespace or file used as a namespace (namespace_name); TitleCase when the file is a type (TypeName.zig)");
    try line(w, "type", "TitleCase (StructName, ShortList); a function that returns a type is TitleCase too");
    try line(w, "function", "camelCase (functionName, methodName); the standard library follows this");
    try line(w, "variable", "snake_case (global_var, field_name)");
    try line(w, "constant", "snake_case, no ALL_CAPS (const_name)");
    try line(w, "private", "no prefix: declarations are private unless pub; acronyms are words (xml_document, XmlParser, readU32Be)");
    try w.print("use: {d} planets, field value {d}, const_name {d}\n", .{ planets.field_name.len, functionName(.{ .field = global_var }), const_name });
    try w.flush();
}
