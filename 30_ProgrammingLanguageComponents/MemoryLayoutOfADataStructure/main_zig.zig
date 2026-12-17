// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// A packed struct has exact bit positions: the first field is the lowest bit.
const Rs232P9 = packed struct(u16) {
    cd: bool = false,
    rd: bool = false,
    td: bool = false,
    dtr: bool = false,
    sg: bool = false,
    dsr: bool = false,
    rts: bool = false,
    cts: bool = false,
    ri: bool = false,
    _pad: u7 = 0,
};

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const p = Rs232P9{ .ri = true, .td = true, .cd = true };
    const word: u16 = @bitCast(p);
    try w.print("RS-232 9-pin plug as a Zig packed struct(u16) of nine bools\n", .{});
    try w.print("size: {d} bytes\n", .{@sizeOf(Rs232P9)});
    try w.print("word: 0x{x:0>4}\n", .{word});
    try w.print("CD={d} RD={d} TD={d} DTR={d} SG={d} DSR={d} RTS={d} CTS={d} RI={d}\n", .{
        @intFromBool(p.cd),  @intFromBool(p.rd),  @intFromBool(p.td),
        @intFromBool(p.dtr), @intFromBool(p.sg),  @intFromBool(p.dsr),
        @intFromBool(p.rts), @intFromBool(p.cts), @intFromBool(p.ri),
    });
    try w.flush();
}
