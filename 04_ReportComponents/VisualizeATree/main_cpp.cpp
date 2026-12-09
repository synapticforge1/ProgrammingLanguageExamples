// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Adapted from the Rosetta Code C++ solution (GFDL 1.3): its recursive display() now prints the shared pprint layout of the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>
#include <vector>

struct Node {
    int key = 0;
    std::vector<Node> kids;  // empty for a leaf

    Node(int k) : key(k) {}
    Node(std::vector<Node> k) : kids(std::move(k)) {}
};

void flat(std::ostream &os, const Node &n) {
    if (n.kids.empty()) {
        os << n.key;
        return;
    }
    os << '(';
    for (size_t i = 0; i < n.kids.size(); i++) {
        if (i) os << ", ";
        flat(os, n.kids[i]);
    }
    os << ')';
}

void display(std::ostream &os, const Node &n, size_t indent) {
    if (n.kids.empty()) {
        os << n.key;
        return;
    }
    os << '(';
    for (size_t i = 0; i < n.kids.size(); i++) {
        if (i) os << ",\n" << std::string(indent + 1, ' ');
        display(os, n.kids[i], indent + 1);
    }
    os << ')';
}

using T = std::vector<Node>;

int main() {
    std::vector<Node> trees = {
        Node(T{1, 2, 3, 4, 5, 6, 7, 8}),
        Node(T{1, Node(T{Node(T{2, 3}), Node(T{4, Node(T{5, Node(T{Node(T{6, 7}), 8})})})})}),
        Node(T{Node(T{Node(T{Node(T{1, 2}), 3}), 4}), 5, 6, 7, 8}),
    };
    for (const Node &t : trees) {
        std::cout << "\nTree ";
        flat(std::cout, t);
        std::cout << " can be pprint'd as:\n";
        display(std::cout, t, 0);
        std::cout << '\n';
    }
    return 0;
}
