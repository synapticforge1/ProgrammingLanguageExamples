// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for this toolchain: its Qt QDomDocument calls (walk the Student elements, print the Name attribute) are replaced by a small hand-written scanner, because zig c++ has no Qt; the shared test data is kept. See ATTRIBUTION.md.
#include <iostream>
#include <string>
#include <cctype>
#include <cstdlib>

// Append one code point as UTF-8.
static void put_utf8(std::string &out, unsigned cp)
{
    if (cp < 0x80) out += (char)cp;
    else if (cp < 0x800) { out += (char)(0xC0 | (cp >> 6)); out += (char)(0x80 | (cp & 0x3F)); }
    else if (cp < 0x10000) { out += (char)(0xE0 | (cp >> 12)); out += (char)(0x80 | ((cp >> 6) & 0x3F)); out += (char)(0x80 | (cp & 0x3F)); }
    else { out += (char)(0xF0 | (cp >> 18)); out += (char)(0x80 | ((cp >> 12) & 0x3F)); out += (char)(0x80 | ((cp >> 6) & 0x3F)); out += (char)(0x80 | (cp & 0x3F)); }
}

// Decode the XML entities and character references of an attribute value.
static std::string decode(const std::string &s)
{
    std::string out;
    for (size_t i = 0; i < s.size();) {
        if (s[i] == '&') {
            size_t semi = s.find(';', i);
            if (semi != std::string::npos) {
                std::string ref = s.substr(i + 1, semi - i - 1);
                if (ref[0] == '#') put_utf8(out, ref[1] == 'x' ? (unsigned)std::strtoul(ref.c_str() + 2, nullptr, 16) : (unsigned)std::strtoul(ref.c_str() + 1, nullptr, 10));
                else if (ref == "amp") out += '&';
                else if (ref == "lt") out += '<';
                else if (ref == "gt") out += '>';
                else if (ref == "quot") out += '"';
                else if (ref == "apos") out += '\'';
                i = semi + 1;
                continue;
            }
        }
        out += s[i++];
    }
    return out;
}

static void print_names(const std::string &xml)
{
    size_t p = 0;
    while ((p = xml.find('<', p)) != std::string::npos) {
        p++;
        if (p >= xml.size() || xml[p] == '/' || xml[p] == '!' || xml[p] == '?') continue;
        size_t ns = p;
        while (p < xml.size() && (std::isalnum((unsigned char)xml[p]) || xml[p] == '_' || xml[p] == ':' || xml[p] == '-' || xml[p] == '.')) p++;
        bool is_student = xml.compare(ns, p - ns, "Student") == 0;
        while (p < xml.size() && xml[p] != '>') {
            while (p < xml.size() && (std::isspace((unsigned char)xml[p]) || xml[p] == '/')) p++;
            if (p >= xml.size() || xml[p] == '>') break;
            size_t as = p;
            while (p < xml.size() && xml[p] != '=' && !std::isspace((unsigned char)xml[p]) && xml[p] != '>') p++;
            std::string attr = xml.substr(as, p - as);
            while (p < xml.size() && std::isspace((unsigned char)xml[p])) p++;
            if (p >= xml.size() || xml[p] != '=') continue;
            p++;
            while (p < xml.size() && std::isspace((unsigned char)xml[p])) p++;
            char quote = xml[p++];
            size_t vs = p;
            while (p < xml.size() && xml[p] != quote) p++;
            std::string value = xml.substr(vs, p - vs);
            if (p < xml.size()) p++;
            if (is_student && attr == "Name") std::cout << decode(value) << '\n';
        }
    }
}

int main()
{
    const std::string xml =
        "<Students>\n"
        "    <Student Name=\"April\" Gender=\"F\" DateOfBirth=\"1989-01-02\" />\n"
        "    <Student Name=\"Bob\" Gender=\"M\"  DateOfBirth=\"1990-03-04\" />\n"
        "    <Student Name=\"Chad\" Gender=\"M\"  DateOfBirth=\"1991-05-06\" />\n"
        "    <Student Name=\"Dave\" Gender=\"M\"  DateOfBirth=\"1992-07-08\">\n"
        "        <Pet Type=\"dog\" Name=\"Rover\" />\n"
        "    </Student>\n"
        "    <Student DateOfBirth=\"1993-09-10\" Gender=\"F\" Name=\"&#x00C9;mily\" />\n"
        "</Students>\n";
    print_names(xml);
    return 0;
}
