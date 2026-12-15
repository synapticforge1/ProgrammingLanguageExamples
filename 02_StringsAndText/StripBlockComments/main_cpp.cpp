// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code's C++ solution needs Boost.Regex and strips only non-nested comments, which the shared data does not allow). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <iostream>
#include <stdexcept>
#include <string>

// Strips first nest of block comments
static std::string commentstripper1(const std::string &txt, const std::string &deliml, const std::string &delimr) {
    std::size_t indx = txt.find(deliml);
    if (indx == std::string::npos) {
        return txt;
    }
    std::string rest = commentstripper1(txt.substr(indx + deliml.size()), deliml, delimr);
    std::size_t indx2 = rest.find(delimr);
    if (indx2 == std::string::npos) {
        throw std::runtime_error("Cannot find closing comment delimiter in " + rest);
    }
    return txt.substr(0, indx) + rest.substr(indx2 + delimr.size());
}

// Strips nests of block comments
static std::string commentstripper(std::string txt, const std::string &deliml = "/*", const std::string &delimr = "*/") {
    while (txt.find(deliml) != std::string::npos) {
        txt = commentstripper1(txt, deliml, delimr);
    }
    return txt;
}

int main() {
    std::cout << "\nNON-NESTED BLOCK COMMENT EXAMPLE:\n";
    std::string sample =
        "  /**\n"
        "   * Some comments\n"
        "   * longer comments here that we can parse.\n"
        "   *\n"
        "   * Rahoo \n"
        "   */\n"
        "   function subroutine() {\n"
        "    a = /* inline comment */ b + c ;\n"
        "   }\n"
        "   /*/ <-- tricky comments */\n"
        "\n"
        "   /**\n"
        "    * Another comment.\n"
        "    */\n"
        "    function something() {\n"
        "    }";
    std::cout << commentstripper(sample) << "\n";

    std::cout << "\nNESTED BLOCK COMMENT EXAMPLE:\n";
    sample =
        "  /**\n"
        "   * Some comments\n"
        "   * longer comments here that we can parse.\n"
        "   *\n"
        "   * Rahoo \n"
        "   *//*\n"
        "   function subroutine() {\n"
        "    a = /* inline comment */ b + c ;\n"
        "   }\n"
        "   /*/ <-- tricky comments */\n"
        "   */\n"
        "   /**\n"
        "    * Another comment.\n"
        "    */\n"
        "    function something() {\n"
        "    }";
    std::cout << commentstripper(sample) << "\n";
    return 0;
}
