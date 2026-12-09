// Rosetta Code: URL parser - https://rosettacode.org/wiki/URL_parser
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// RFC 3986 generic syntax (Appendix B split), then authority = [userinfo@]host[:port].
// No normalization and no percent-decoding.
fn parse(w: *std.Io.Writer, url: []const u8) !void {
    var rest: []const u8 = url;
    var scheme: ?[]const u8 = null;
    var authority: ?[]const u8 = null;
    var query: []const u8 = "";
    var fragment: []const u8 = "";

    if (std.mem.indexOfScalar(u8, rest, '#')) |i| {
        fragment = rest[i + 1 ..];
        rest = rest[0..i];
    }
    if (std.mem.indexOfScalar(u8, rest, '?')) |i| {
        query = rest[i + 1 ..];
        rest = rest[0..i];
    }
    if (std.mem.indexOfScalar(u8, rest, ':')) |i| {
        if (i > 0 and std.mem.indexOfScalar(u8, rest[0..i], '/') == null) {
            scheme = rest[0..i];
            rest = rest[i + 1 ..];
        }
    }
    if (std.mem.startsWith(u8, rest, "//")) {
        rest = rest[2..];
        const j = std.mem.indexOfScalar(u8, rest, '/') orelse rest.len;
        authority = rest[0..j];
        rest = rest[j..];
    }

    try w.print("Parsing {s}\n", .{url});
    if (scheme) |s| try w.print("scheme: {s}\n", .{s});
    if (authority) |auth| {
        var hostport = auth;
        if (std.mem.lastIndexOfScalar(u8, auth, '@')) |at| {
            const userinfo = auth[0..at];
            hostport = auth[at + 1 ..];
            if (std.mem.indexOfScalar(u8, userinfo, ':')) |c| {
                try w.print("username: {s}\n", .{userinfo[0..c]});
                try w.print("password: {s}\n", .{userinfo[c + 1 ..]});
            } else {
                try w.print("username: {s}\n", .{userinfo});
            }
        }
        var host = hostport;
        var port: []const u8 = "";
        if (std.mem.lastIndexOfScalar(u8, hostport, ':')) |colon| {
            const after_bracket = if (std.mem.lastIndexOfScalar(u8, hostport, ']')) |rb| colon > rb else true;
            if (after_bracket) {
                host = hostport[0..colon];
                port = hostport[colon + 1 ..];
            }
        }
        if (host.len > 0) try w.print("host: {s}\n", .{host});
        if (port.len > 0) try w.print("port: {s}\n", .{port});
    }
    if (rest.len > 0) try w.print("path: {s}\n", .{rest});
    if (query.len > 0) try w.print("query: {s}\n", .{query});
    if (fragment.len > 0) try w.print("fragment: {s}\n", .{fragment});
    try w.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const urls = [_][]const u8{
        "foo://example.com:8042/over/there?name=ferret#nose",
        "urn:example:animal:ferret:nose",
        "jdbc:mysql://test_user:ouupppssss@localhost:3306/sakila?profileSQL=true",
        "ftp://ftp.is.co.za/rfc/rfc1808.txt",
        "http://www.ietf.org/rfc/rfc2396.txt#header1",
        "ldap://[2001:db8::7]/c=GB?objectClass=one&objectClass=two",
        "mailto:John.Doe@example.com",
        "news:comp.infosystems.www.servers.unix",
        "tel:+1-816-555-1212",
        "telnet://192.0.2.16:80/",
        "urn:oasis:names:specification:docbook:dtd:xml:4.1.2",
        "ssh://alice@example.com",
        "https://bob:pass@example.com/place",
        "http://example.com/?a=1&b=2+2&c=3&c=4&d=%65%6e%63%6F%64%65%64",
    };
    for (urls) |url| try parse(w, url);
    try w.flush();
}
