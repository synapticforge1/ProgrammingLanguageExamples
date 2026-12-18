// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_c.c (the Rosetta Code C++ solution needs libxml2, which zig's C++ toolchain does not have). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A small hand-written tag search (plain elements and attributes only) stands in for the three XPath queries.
#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
#include <vector>

static std::string doc;

// Every start tag of an element called `tag`, in document order (the XPath //tag): the offset of its '<'.
std::vector<size_t> find_all(const std::string& tag) {
    std::vector<size_t> found;
    for (size_t p = doc.find('<'); p != std::string::npos; p = doc.find('<', p + 1)) {
        if (doc.compare(p + 1, tag.size(), tag) == 0) {
            char c = doc[p + 1 + tag.size()];
            if (c == ' ' || c == '>' || c == '/' || c == '\n' || c == '\t' || c == '\r') found.push_back(p);
        }
    }
    return found;
}

// The value of attribute `name` in the start tag at `open`.
std::string attribute(size_t open, const std::string& name) {
    size_t end = doc.find('>', open);
    std::string key = " " + name + "=\"";
    size_t a = doc.find(key, open);
    if (a == std::string::npos || a > end) return "";
    a += key.size();
    return doc.substr(a, doc.find('"', a) - a);
}

// The text between the start tag at `open` and the next '<' (the text() of a leaf element).
std::string inner_text(size_t open) {
    size_t from = doc.find('>', open) + 1;
    return doc.substr(from, doc.find('<', from) - from);
}

int main() {
    std::ifstream in("rsc/test3.xml", std::ios::binary);
    doc.assign(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());

    // //item[1]: the first item
    size_t item = find_all("item")[0];
    std::cout << "For the first item :  upc = " << attribute(item, "upc") << " and stock = " << attribute(item, "stock") << "\n";

    // //price/text()
    std::cout << "\nThe prices of each item are : ";
    for (size_t p : find_all("price")) std::cout << inner_text(p) << "  ";
    std::cout << "\n";

    // //name
    std::cout << "\nThe names of each item are as follows :\n";
    for (size_t n : find_all("name")) std::cout << "  " << inner_text(n) << "\n";
    return 0;
}
