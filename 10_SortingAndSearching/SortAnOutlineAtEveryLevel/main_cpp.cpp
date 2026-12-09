// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py: the Rosetta Code C++ solution repairs bad indentation and sorts path-joined strings (no outline tree, no parse errors, no root line), so it cannot produce the shared output that raises errors on bad outlines. Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

struct Node { std::string text; int level; int parent; };

struct Outline {
    std::vector<Node> nodes;
    std::string indent;

    // like the Python split_line: all-blank lines give (line, " ")
    static void split_line(const std::string& line, std::string& blank, std::string& content) {
        size_t i = line.find_first_not_of(" \t");
        if (i == std::string::npos) { blank = line; content = " "; return; }
        blank = line.substr(0, i);
        content = line.substr(i);
    }

    explicit Outline(const std::string& text) {
        std::vector<std::string> lines;
        size_t start = 0;
        for (;;) {
            size_t e = text.find('\n', start);
            lines.push_back(text.substr(start, e == std::string::npos ? e : e - start));
            if (e == std::string::npos) break;
            start = e + 1;
        }
        indent = "    ";
        std::string blank, content;
        for (auto& l : lines) {
            split_line(l, blank, content);
            if (!blank.empty()) { indent = blank; break; }
        }
        if (indent.find(' ') != std::string::npos && indent.find('\t') != std::string::npos)
            throw std::runtime_error("Mixed tabs and spaces are not allowed");
        nodes.push_back({"", 0, -1});
        int parent = 0, prev = 0;
        for (size_t i = 0; i < lines.size(); i++) {
            split_line(lines[i], blank, content);
            int cur = blank.size() / indent.size();
            if (cur * indent.size() != blank.size())
                throw std::runtime_error("Invalid indentation on line " + std::to_string(i));
            if (cur > prev) parent = (int)i;
            else if (cur < prev) {
                parent = -1;
                for (int k = (int)nodes.size() - 1; k >= 0; k--)
                    if (nodes[k].level == cur) { parent = k; break; }
            }
            prev = cur;
            nodes.push_back({content, cur + 1, parent});
        }
    }

    // mode: 0 as given, 1 ascending, 2 descending
    void render(int node, int mode, std::string& out) const {
        for (int i = 0; i < nodes[node].level; i++) out += indent;
        out += nodes[node].text + "\n";
        std::vector<int> kids;
        for (size_t i = 0; i < nodes.size(); i++) if (nodes[i].parent == node) kids.push_back((int)i);
        if (mode == 1) std::stable_sort(kids.begin(), kids.end(), [&](int a, int b) { return nodes[a].text < nodes[b].text; });
        if (mode == 2) std::stable_sort(kids.begin(), kids.end(), [&](int a, int b) { return nodes[a].text > nodes[b].text; });
        for (int k : kids) render(k, mode, out);
    }

    std::string str(int mode) const { std::string s; render(0, mode, s); return s; }
};

int main() {
    Outline spaces("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
    Outline tabs("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon");
    std::cout << "Given the text containing spaces: " << spaces.str(0) << "\n";
    std::cout << "The ascending sorted text is: " << spaces.str(1) << "\n";
    std::cout << "The descending sorted text is: " << spaces.str(2) << "\n";
    std::cout << "Given the text containing tabs: " << tabs.str(0) << "\n";
    std::cout << "The ascending sorted text is: " << tabs.str(1) << "\n";
    std::cout << "The descending sorted text is: " << tabs.str(2) << "\n";

    std::cout << "Trying to parse the first bad outline:\n";
    try {
        Outline bad1("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu");
    } catch (const std::exception& e) { std::cout << "Error: " << e.what() << "\n"; }
    std::cout << "Trying to parse the second bad outline:\n";
    try {
        Outline bad2("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
    } catch (const std::exception& e) { std::cout << "Error: " << e.what() << "\n"; }
}
