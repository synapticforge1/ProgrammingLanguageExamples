// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for this toolchain: its kxml library and the removed std.xml are not available, so a small hand-written scanner replaces readDocument; the shared test data and the walk (print the Name of every Student element) are kept. See ATTRIBUTION.md.
import std.stdio;
import std.conv : to, parse;
import std.ascii : isAlphaNum, isWhite;
import std.utf : encode;

string xmlinput =
"<Students>
    <Student Name=\"April\" Gender=\"F\" DateOfBirth=\"1989-01-02\" />
    <Student Name=\"Bob\" Gender=\"M\"  DateOfBirth=\"1990-03-04\" />
    <Student Name=\"Chad\" Gender=\"M\"  DateOfBirth=\"1991-05-06\" />
    <Student Name=\"Dave\" Gender=\"M\"  DateOfBirth=\"1992-07-08\">
        <Pet Type=\"dog\" Name=\"Rover\" />
    </Student>
    <Student DateOfBirth=\"1993-09-10\" Gender=\"F\" Name=\"&#x00C9;mily\" />
</Students>";

// Decode the XML entities and character references of an attribute value.
string decode(string s)
{
    string result;
    size_t i = 0;
    while (i < s.length) {
        if (s[i] == '&') {
            size_t semi = i + 1;
            while (semi < s.length && s[semi] != ';') semi++;
            if (semi < s.length) {
                string r = s[i + 1 .. semi];
                if (r.length > 1 && r[0] == '#') {
                    dchar cp = (r[1] == 'x') ? cast(dchar) to!uint(r[2 .. $], 16) : cast(dchar) to!uint(r[1 .. $]);
                    char[4] buf;
                    result ~= buf[0 .. encode(buf, cp)];
                } else if (r == "amp") result ~= '&';
                else if (r == "lt") result ~= '<';
                else if (r == "gt") result ~= '>';
                else if (r == "quot") result ~= '"';
                else if (r == "apos") result ~= '\'';
                i = semi + 1;
                continue;
            }
        }
        result ~= s[i++];
    }
    return result;
}

void printNames(string xml)
{
    size_t p = 0;
    while (p < xml.length) {
        if (xml[p] != '<') { p++; continue; }
        p++;
        if (p >= xml.length || xml[p] == '/' || xml[p] == '!' || xml[p] == '?') continue;
        size_t ns = p;
        while (p < xml.length && (isAlphaNum(xml[p]) || xml[p] == '_' || xml[p] == ':' || xml[p] == '-' || xml[p] == '.')) p++;
        bool isStudent = xml[ns .. p] == "Student";
        while (p < xml.length && xml[p] != '>') {
            while (p < xml.length && (isWhite(xml[p]) || xml[p] == '/')) p++;
            if (p >= xml.length || xml[p] == '>') break;
            size_t an = p;
            while (p < xml.length && xml[p] != '=' && !isWhite(xml[p]) && xml[p] != '>') p++;
            string attr = xml[an .. p];
            while (p < xml.length && isWhite(xml[p])) p++;
            if (p >= xml.length || xml[p] != '=') continue;
            p++;
            while (p < xml.length && isWhite(xml[p])) p++;
            char quote = xml[p++];
            size_t vs = p;
            while (p < xml.length && xml[p] != quote) p++;
            string value = xml[vs .. p];
            if (p < xml.length) p++;
            if (isStudent && attr == "Name") writeln(decode(value));
        }
    }
}

void main()
{
    printNames(xmlinput);
}
