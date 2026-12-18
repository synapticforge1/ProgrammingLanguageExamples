// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Transliterated from main_py.py (Rosetta Code has no Zig solution); Zig's standard library has no XML parser, so a small hand-written scanner prints the Name of every Student element. Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const xml_text =
    \\<Students>
    \\    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    \\    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    \\    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    \\    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
    \\        <Pet Type="dog" Name="Rover" />
    \\    </Student>
    \\    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
    \\</Students>
;

fn isSpace(c: u8) bool {
    return c == ' ' or c == '\t' or c == '\n' or c == '\r';
}

fn isNameChar(c: u8) bool {
    return std.ascii.isAlphanumeric(c) or c == '_' or c == ':' or c == '-' or c == '.';
}

// Write an attribute value, decoding the XML entities and character references.
fn writeValue(w: *std.Io.Writer, s: []const u8) !void {
    var i: usize = 0;
    while (i < s.len) {
        if (s[i] == '&') {
            if (std.mem.indexOfScalarPos(u8, s, i, ';')) |semi| {
                const r = s[i + 1 .. semi];
                if (r.len > 1 and r[0] == '#') {
                    const cp: u21 = if (r[1] == 'x')
                        try std.fmt.parseInt(u21, r[2..], 16)
                    else
                        try std.fmt.parseInt(u21, r[1..], 10);
                    var buf: [4]u8 = undefined;
                    const n = try std.unicode.utf8Encode(cp, &buf);
                    try w.writeAll(buf[0..n]);
                } else if (std.mem.eql(u8, r, "amp")) {
                    try w.writeAll("&");
                } else if (std.mem.eql(u8, r, "lt")) {
                    try w.writeAll("<");
                } else if (std.mem.eql(u8, r, "gt")) {
                    try w.writeAll(">");
                } else if (std.mem.eql(u8, r, "quot")) {
                    try w.writeAll("\"");
                } else if (std.mem.eql(u8, r, "apos")) {
                    try w.writeAll("'");
                }
                i = semi + 1;
                continue;
            }
        }
        try w.writeByte(s[i]);
        i += 1;
    }
    try w.writeByte('\n');
}

fn printNames(w: *std.Io.Writer, xml: []const u8) !void {
    var p: usize = 0;
    while (p < xml.len) {
        if (xml[p] != '<') {
            p += 1;
            continue;
        }
        p += 1;
        if (p >= xml.len or xml[p] == '/' or xml[p] == '!' or xml[p] == '?') continue;
        const ns = p;
        while (p < xml.len and isNameChar(xml[p])) p += 1;
        const is_student = std.mem.eql(u8, xml[ns..p], "Student");
        while (p < xml.len and xml[p] != '>') {
            while (p < xml.len and (isSpace(xml[p]) or xml[p] == '/')) p += 1;
            if (p >= xml.len or xml[p] == '>') break;
            const an = p;
            while (p < xml.len and xml[p] != '=' and !isSpace(xml[p]) and xml[p] != '>') p += 1;
            const attr = xml[an..p];
            while (p < xml.len and isSpace(xml[p])) p += 1;
            if (p >= xml.len or xml[p] != '=') continue;
            p += 1;
            while (p < xml.len and isSpace(xml[p])) p += 1;
            const quote = xml[p];
            p += 1;
            const vs = p;
            while (p < xml.len and xml[p] != quote) p += 1;
            const value = xml[vs..p];
            if (p < xml.len) p += 1;
            if (is_student and std.mem.eql(u8, attr, "Name")) try writeValue(w, value);
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try printNames(w, xml_text);
    try w.flush();
}
