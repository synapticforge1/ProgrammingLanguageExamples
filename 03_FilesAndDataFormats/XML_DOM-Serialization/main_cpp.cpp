// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for this toolchain (zig run has no libxml2, so a small hand-written DOM replaces xmlNewDoc/xmlNewNode/xmlAddChild/xmlSaveFile and the result goes to stdout). See ATTRIBUTION.md.
#include <iostream>
#include <memory>
#include <string>
#include <vector>

// A minimal DOM: an element has a name, text and child elements.
struct Node {
    std::string name;
    std::string text;
    std::vector<std::unique_ptr<Node>> children;
    Node(std::string n, std::string t = "") : name(std::move(n)), text(std::move(t)) {}
    void add_child(std::unique_ptr<Node> c) { children.push_back(std::move(c)); }
};

// Pretty-print like Python's minidom: text-only elements stay on one line.
void serialize(const Node& n, int depth) {
    std::string pad(4 * depth, ' ');
    if (n.children.empty()) {
        std::cout << pad << "<" << n.name << ">" << n.text << "</" << n.name << ">\n";
        return;
    }
    std::cout << pad << "<" << n.name << ">\n";
    for (const auto& c : n.children) serialize(*c, depth + 1);
    std::cout << pad << "</" << n.name << ">\n";
}

auto main() -> int {
    auto root = std::make_unique<Node>("root");
    root->add_child(std::make_unique<Node>("element", "Some text here"));

    std::cout << "<?xml version=\"1.0\" ?>\n";
    serialize(*root, 0);
    return 0;
}
