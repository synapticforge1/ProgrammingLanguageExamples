// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no classes: a Shape holds a pointer to a table of functions (the virtual table) and a Circle embeds its Point.
const std = @import("std");

const Point = struct {
    shape: Shape = .{ .printFn = print },
    x: f64 = 0,
    y: f64 = 0,

    fn init(x: f64, y: f64) Point {
        return .{ .x = x, .y = y };
    }
    fn print(s: *const Shape, w: *std.Io.Writer) std.Io.Writer.Error!void {
        const self: *const Point = @fieldParentPtr("shape", s);
        try w.print("<Point x: {d:.6} y: {d:.6}>\n", .{ self.x, self.y });
    }
};

const Circle = struct {
    shape: Shape = .{ .printFn = print },
    x: f64 = 0,
    y: f64 = 0,
    r: f64 = 1,

    fn init(x: f64, y: f64, r: f64) Circle {
        return .{ .x = x, .y = y, .r = r };
    }
    fn print(s: *const Shape, w: *std.Io.Writer) std.Io.Writer.Error!void {
        const self: *const Circle = @fieldParentPtr("shape", s);
        try w.print("<Circle x: {d:.6} y: {d:.6} radius: {d:.6}>\n", .{ self.x, self.y, self.r });
    }
};

const Shape = struct {
    printFn: *const fn (*const Shape, *std.Io.Writer) std.Io.Writer.Error!void,

    fn print(self: *const Shape, w: *std.Io.Writer) !void {
        try self.printFn(self, w);
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var points = [_]Point{ Point.init(0, 0), Point.init(3, 4), Point.init(0, 4), Point.init(3, 0) };
    var circles = [_]Circle{
        Circle.init(0, 0, 1), Circle.init(3, 4, 1), Circle.init(3, 4, 7),
        Circle.init(0, 0, 10), Circle.init(127, 0, 1),
    };
    for (&points) |*q| try q.shape.print(w);
    for (&circles) |*q| try q.shape.print(w);

    var p = Point.init(1.25, 3.87);
    try p.shape.print(w);
    p.x = 10.81;
    try p.shape.print(w);
    var c = Circle.init(p.x, p.y, 21.4);
    try c.shape.print(w);
    c.x = 1.0;
    try c.shape.print(w);
    try w.flush();
}
