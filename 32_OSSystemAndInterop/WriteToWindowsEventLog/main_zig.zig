// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

extern "advapi32" fn RegisterEventSourceW(server: ?[*:0]const u16, source: [*:0]const u16) callconv(.winapi) ?*anyopaque;
extern "advapi32" fn ReportEventW(h: *anyopaque, kind: u16, category: u16, id: u32, sid: ?*anyopaque, num_strings: u16, data_size: u32, strings: [*]const [*:0]const u16, raw: ?*anyopaque) callconv(.winapi) i32;
extern "advapi32" fn DeregisterEventSource(h: *anyopaque) callconv(.winapi) i32;

pub fn main(init: std.process.Init) !void {
    const source = std.unicode.utf8ToUtf16LeStringLiteral("WriteToWindowsEventLog");
    const message = std.unicode.utf8ToUtf16LeStringLiteral("Rosetta Code example: write to the Windows event log");

    const h = RegisterEventSourceW(null, source) orelse {
        std.debug.print("RegisterEventSource failed\n", .{});
        std.process.exit(1);
    };
    const strings = [_][*:0]const u16{message};
    // EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
    const ok = ReportEventW(h, 4, 0, 1000, null, 1, 0, &strings, null);
    _ = DeregisterEventSource(h);
    if (ok == 0) {
        std.debug.print("ReportEvent failed\n", .{});
        std.process.exit(1);
    }

    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("Wrote event 1000 (Information) from source WriteToWindowsEventLog to the Windows Application log\n", .{});
    try w.flush();
}
