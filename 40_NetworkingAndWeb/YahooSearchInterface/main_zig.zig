// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
// The markup is matched with plain string searches (std.mem.indexOfPos), no regex library.
const std = @import("std");

const YahooResult = struct {
    title: []const u8,
    content: []const u8,
    url: []const u8,
};

// strip <...> tags and decode &amp;, like RC's fix()
fn fix(alloc: std.mem.Allocator, x: []const u8) ![]const u8 {
    var out: std.ArrayList(u8) = .empty;
    var i: usize = 0;
    while (i < x.len) {
        if (x[i] == '<') {
            while (i < x.len and x[i] != '>') i += 1;
            i += 1;
        } else if (std.mem.startsWith(u8, x[i..], "&amp;")) {
            try out.append(alloc, '&');
            i += 5;
        } else {
            try out.append(alloc, x[i]);
            i += 1;
        }
    }
    return out.items;
}

const YahooSearch = struct {
    alloc: std.mem.Allocator,
    io: std.Io,
    query: []const u8,
    page: u32,
    url: []const u8, // the live URL this page would have been fetched from (not used, see above)
    content: []const u8,

    fn init(alloc: std.mem.Allocator, io: std.Io, query: []const u8, page: u32) !YahooSearch {
        const url = try std.fmt.allocPrint(alloc, "http://search.yahoo.com/search?p={s}&b={d}", .{ query, (page - 1) * 10 + 1 });
        const name = try std.fmt.allocPrint(alloc, "rsc/yahoo_results_p{d}.html", .{page});
        const content = try std.Io.Dir.cwd().readFileAlloc(io, name, alloc, .limited(1 << 20));
        return .{ .alloc = alloc, .io = io, .query = query, .page = page, .url = url, .content = content };
    }

    // <a class="yschttl spt" href="...">TITLE</a></h3></div>SUMMARY</div> ... <span class=url>URL</span>
    fn searchResults(self: YahooSearch) ![]YahooResult {
        var results: std.ArrayList(YahooResult) = .empty;
        const s = self.content;
        var pos: usize = 0;
        while (std.mem.indexOfPos(u8, s, pos, "<a class=\"yschttl spt\" href=\"")) |a| {
            const t = (std.mem.indexOfPos(u8, s, a, "\">") orelse break) + 2;
            const b = std.mem.indexOfPos(u8, s, t, "</a></h3></div>") orelse break;
            const sum = b + "</a></h3></div>".len;
            const c = std.mem.indexOfPos(u8, s, sum, "</div>") orelse break;
            const u = (std.mem.indexOfPos(u8, s, c, "<span class=url>") orelse break) + "<span class=url>".len;
            const e = std.mem.indexOfPos(u8, s, u, "</span>") orelse break;
            try results.append(self.alloc, .{
                .title = try fix(self.alloc, s[t..b]),
                .content = try fix(self.alloc, s[sum..c]),
                .url = try fix(self.alloc, s[u..e]),
            });
            pos = e;
        }
        return results.items;
    }

    fn nextPage(self: YahooSearch) !YahooSearch {
        return init(self.alloc, self.io, self.query, self.page + 1);
    }
};

fn show(w: *std.Io.Writer, x: YahooSearch) !void {
    try w.print("Page {d}\n", .{x.page});
    for (try x.searchResults()) |r| {
        try w.print("Title: {s}\nSummary: {s}\nURL: {s}\n\n", .{ r.title, r.content, r.url });
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const alloc = init.arena.allocator();
    const x = try YahooSearch.init(alloc, init.io, "rosetta code", 1);
    try show(w, x);
    try show(w, try x.nextPage());
    try w.flush();
}
