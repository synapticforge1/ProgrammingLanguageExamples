// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads argv[1] or rsc/input.txt.
#include <fstream>
#include <iostream>
#include <iterator>
#include <regex>
#include <sstream>
#include <string>

static bool readFile(const std::string &name, std::string &out) {
    std::ifstream f(name, std::ios::binary);
    if (!f) return false;
    std::ostringstream ss;
    ss << f.rdbuf();
    out = ss.str();
    return true;
}

int main(int argc, char *argv[]) {
    std::string input;
    if (!readFile(argc > 1 ? argv[1] : "rsc/input.txt", input)) {
        std::cerr << "Error opening input file\n";
        return 1;
    }
    const std::regex re(R"re((\s)include\("([^"]+)"\)(\s))re");
    std::string output;
    std::size_t last = 0;
    for (std::sregex_iterator it(input.begin(), input.end(), re), end; it != end; ++it) {
        const std::smatch &m = *it;
        output.append(input, last, m.position(0) - last);
        std::string content;
        if (readFile(m[2].str(), content)) {
            output += m[1].str() + content + m[3].str();
        } else {
            std::cerr << "Warning: unable to open " << m[2].str() << "\n";
            output += m[0].str();
        }
        last = m.position(0) + m.length(0);
    }
    output.append(input, last, std::string::npos);
    std::cout << output;
    return 0;
}
