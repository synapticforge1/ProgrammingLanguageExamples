// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_cs.cs (Rosetta Code has no Zig solution). Captures the stack with std.debug.captureCurrentStackTrace and looks each address up with the debug info (SelfInfo.getSymbols); prints the function name and base file name:line only, no address. Frames above main (the Zig and C runtime start-up) are left out because they vary. See ATTRIBUTION.md.
const std = @import("std");

var out: *std.Io.Writer = undefined;

noinline fn inner(io: std.Io) !void {
    var addrs: [32]usize = undefined;
    const trace = std.debug.captureCurrentStackTrace(.{}, &addrs);
    const di = try std.debug.getSelfDebugInfo();
    var arena: std.heap.ArenaAllocator = .init(std.heap.page_allocator);
    defer arena.deinit();
    for (trace.return_addresses) |ra| {
        var symbols: std.ArrayList(std.debug.Symbol) = .empty;
        try di.getSymbols(io, arena.allocator(), arena.allocator(), ra - 1, false, &symbols);
        for (symbols.items) |s| {
            const name = s.name orelse "?";
            const sl = s.source_location orelse continue;
            try out.print("{s}\n    at {s}:{d}\n", .{ name, std.fs.path.basename(sl.file_name), sl.line });
            if (std.mem.eql(u8, name, "main")) return;
        }
    }
}

noinline fn middle(io: std.Io) !void {
    try inner(io);
    std.mem.doNotOptimizeAway(io);
}

noinline fn outer(io: std.Io) !void {
    try middle(io);
    std.mem.doNotOptimizeAway(io);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    out = &fw.interface;
    try outer(init.io);
    try out.flush();
}
