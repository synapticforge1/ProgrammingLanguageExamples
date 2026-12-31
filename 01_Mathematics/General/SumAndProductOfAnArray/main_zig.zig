// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data and stdout writer. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const numbers = [_]u8{ 1, 2, 3, 4 };
    var sum: u8 = 0;
    var product: u8 = 1;
    for (numbers) |number| {
        product *= number;
        sum += number;
    }
    try w.print("{}\n{}\n", .{ sum, product });
    try w.flush();
}
