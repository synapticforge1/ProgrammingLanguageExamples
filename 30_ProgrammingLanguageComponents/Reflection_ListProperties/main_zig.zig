// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_ts.ts (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no classes or inheritance: Base is embedded in Example. The fields come from @typeInfo at compile time
// (declaration order, which is fixed); prop3 and prop4 are the struct's public functions named prop*.
const std = @import("std");

const Base = struct {
    baseProp: []const u8,
    protectedProp: []const u8 = "inherited protected value",
};

const Example = struct {
    base: Base,
    prop1: []const u8,
    prop2: i32,
    privateProp: []const u8 = "private value",

    pub fn prop3(_: *const Example) []const u8 {
        return "property without backing field";
    }
    pub fn prop4(_: *const Example) []const u8 {
        return "delegated value";
    }
};

fn show(w: *std.Io.Writer, name: []const u8, value: anytype) !void {
    const T = @TypeOf(value);
    if (T == []const u8) {
        try w.print("{s: <13} -> {s}\n", .{ name, value });
    } else {
        try w.print("{s: <13} -> {d}\n", .{ name, value });
    }
}

fn listFields(w: *std.Io.Writer, comptime T: type, obj: T) !void {
    const info = @typeInfo(T).@"struct";
    inline for (info.field_names, info.field_types) |name, ft| {
        if (ft == Base) {
            try listFields(w, Base, @field(obj, name));
        } else {
            try show(w, name, @field(obj, name));
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const example = Example{
        .base = .{ .baseProp = "inherited public value" },
        .prop1 = "abc",
        .prop2 = 1,
    };
    try listFields(w, Example, example);
    inline for (@typeInfo(Example).@"struct".decl_names) |name| {
        try show(w, name, @field(Example, name)(&example));
    }
    try w.flush();
}
