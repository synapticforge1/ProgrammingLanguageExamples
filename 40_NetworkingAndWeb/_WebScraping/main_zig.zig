// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The live fetch runs the `curl` program as a child process (simplest HTTPS client for this Zig version).
const std = @import("std");

const url = "https://www.timeanddate.com/worldclock/timezone/utc";
const saved = "rsc/utc_page.html";
const agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36";

fn fetchLive(init: std.process.Init) ?[]u8 {
    const res = std.process.run(init.gpa, init.io, .{
        .argv = &.{ "curl", "-sfL", "-m", "15", "-A", agent, url },
    }) catch return null;
    init.gpa.free(res.stderr);
    if (res.term == .exited and res.term.exited == 0 and res.stdout.len > 0) return res.stdout;
    init.gpa.free(res.stdout);
    return null;
}

// Text between the '>' ending the tag that starts at `tag` and the next '<'.
fn elementText(page: []const u8, tag: []const u8) ?[]const u8 {
    const s = std.mem.indexOf(u8, page, tag) orelse return null;
    const gt = std.mem.indexOfScalarPos(u8, page, s, '>') orelse return null;
    const lt = std.mem.indexOfScalarPos(u8, page, gt + 1, '<') orelse return null;
    return page[gt + 1 .. lt];
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var offline = if (init.environ_map.get("RC_OFFLINE")) |v| std.mem.eql(u8, v, "1") else false;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    for (args[1..]) |a| {
        if (std.mem.eql(u8, a, "--offline")) offline = true;
    }

    var page: ?[]u8 = null;
    if (!offline) {
        page = fetchLive(init);
        if (page == null) std.debug.print("live fetch failed, using saved page {s}\n", .{saved});
    }
    if (page == null) {
        page = try std.Io.Dir.cwd().readFileAlloc(init.io, saved, init.gpa, .unlimited);
    }
    defer init.gpa.free(page.?);

    const t = elementText(page.?, "id=ct ");
    const d = elementText(page.?, "id=ctdat");
    if (t == null or d == null) {
        std.debug.print("time not found in page\n", .{});
        std.process.exit(1);
    }
    try w.print("{s} {s} UTC\n", .{ d.?, t.? });
    try w.flush();
}
