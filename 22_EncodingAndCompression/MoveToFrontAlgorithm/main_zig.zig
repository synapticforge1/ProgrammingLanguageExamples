// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer, unmanaged ArrayList, overlapping move done backwards). See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const examples = [_][]const u8{ "broood", "bananaaa", "hiphophiphop" };

    for (examples) |example| {
        const encoded = try encode(allocator, example);
        defer allocator.free(encoded);

        const decoded = try decode(allocator, encoded);
        defer allocator.free(decoded);

        try w.print("{s: >14} encodes to [", .{try quoted(example)});
        for (encoded, 0..) |n, i| {
            if (i > 0) try w.writeAll(", ");
            try w.print("{d}", .{n});
        }
        try w.print("], decodes back to '{s}'\n", .{decoded});
        if (!std.mem.eql(u8, example, decoded)) @panic("Whoops!");
    }
    try w.flush();
}

var quote_buf: [32]u8 = undefined;

fn quoted(s: []const u8) ![]const u8 {
    return std.fmt.bufPrint(&quote_buf, "'{s}'", .{s});
}

fn getSymbols(allocator: std.mem.Allocator) ![]u8 {
    var symbols: std.ArrayList(u8) = .empty;
    errdefer symbols.deinit(allocator);

    var c: u8 = 'a';
    while (c <= 'z') : (c += 1) {
        try symbols.append(allocator, c);
    }

    return symbols.toOwnedSlice(allocator);
}

fn moveToFront(symbols: []u8, position: usize) void {
    const char = symbols[position];
    var i = position;
    while (i > 0) : (i -= 1) symbols[i] = symbols[i - 1];
    symbols[0] = char;
}

fn encode(allocator: std.mem.Allocator, input: []const u8) ![]usize {
    var output: std.ArrayList(usize) = .empty;
    errdefer output.deinit(allocator);

    const symbols = try getSymbols(allocator);
    defer allocator.free(symbols);

    for (input) |byte| {
        // Find position of the byte in symbols
        var position: usize = 0;
        for (symbols, 0..) |symbol, i| {
            if (symbol == byte) {
                position = i;
                break;
            }
        }

        moveToFront(symbols, position);
        try output.append(allocator, position);
    }

    return output.toOwnedSlice(allocator);
}

fn decode(allocator: std.mem.Allocator, input: []const usize) ![]u8 {
    var output: std.ArrayList(u8) = .empty;
    errdefer output.deinit(allocator);

    const symbols = try getSymbols(allocator);
    defer allocator.free(symbols);

    for (input) |position| {
        try output.append(allocator, symbols[position]);
        moveToFront(symbols, position);
    }

    return output.toOwnedSlice(allocator);
}
