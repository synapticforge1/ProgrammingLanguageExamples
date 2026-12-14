// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <list>
#include <string>
#include <utility>
#include <vector>

class nest_tree;

bool operator==(const nest_tree&, const nest_tree&);

class nest_tree {
public:
    explicit nest_tree(const std::string& name) : name_(name) {}
    nest_tree& add_child(const std::string& name) {
        children_.emplace_back(name);
        return children_.back();
    }
    const std::string& name() const {
        return name_;
    }
    const std::list<nest_tree>& children() const {
        return children_;
    }
    bool equals(const nest_tree& n) const {
        return name_ == n.name_ && children_ == n.children_;
    }
    // Python repr of the nest form: ('name', [child, ...])
    std::string repr() const {
        return "('" + name_ + "', " + repr_list() + ")";
    }
    std::string repr_list() const {
        std::string s = "[";
        bool first = true;
        for (const nest_tree& child : children_) {
            if (!first) s += ", ";
            first = false;
            s += child.repr();
        }
        return s + "]";
    }
    // pprint with width 25: break what does not fit
    std::string pprint(int indent, int allow) const {
        std::string r = repr();
        if ((int)r.size() <= 25 - indent - allow) return r;
        return "('" + name_ + "',\n" + std::string(indent + 1, ' ') + pprint_list(indent + 1, allow + 1) + ")";
    }
private:
    std::string pprint_list(int indent, int allow) const {
        std::string r = repr_list();
        if ((int)r.size() <= 25 - indent - allow) return r;
        std::string s = "[";
        size_t i = 0;
        for (const nest_tree& child : children_) {
            if (i++) s += ",\n" + std::string(indent + 1, ' ');
            s += child.pprint(indent + 1, i == children_.size() ? allow + 1 : 1);
        }
        return s + "]";
    }
    std::string name_;
    std::list<nest_tree> children_;
};

bool operator==(const nest_tree& a, const nest_tree& b) {
    return a.equals(b);
}

class indent_tree {
public:
    explicit indent_tree(const nest_tree& n) {
        items_.emplace_back(0, n.name());
        from_nest(n, 0);
    }
    void print(std::ostream& out) const {
        std::string r = "[";
        for (size_t i = 0; i < items_.size(); i++)
            r += (i ? ", " : "") + item(i);
        r += "]";
        if (r.size() <= 25) {
            out << r << '\n';
            return;
        }
        for (size_t i = 0; i < items_.size(); i++)
            out << (i ? " " : "[") << item(i) << (i + 1 == items_.size() ? "]" : ",") << '\n';
    }
    nest_tree to_nest() const {
        nest_tree n(items_[0].second);
        to_nest_(n, 1, 0);
        return n;
    }
private:
    std::string item(size_t i) const {
        return "(" + std::to_string(items_[i].first) + ", '" + items_[i].second + "')";
    }
    void from_nest(const nest_tree& n, int level) {
        for (const nest_tree& child : n.children()) {
            items_.emplace_back(level + 1, child.name());
            from_nest(child, level + 1);
        }
    }
    size_t to_nest_(nest_tree& n, size_t pos, int level) const {
        while (pos < items_.size() && items_[pos].first == level + 1) {
            nest_tree& child = n.add_child(items_[pos].second);
            pos = to_nest_(child, pos + 1, level + 1);
        }
        return pos;
    }
    std::vector<std::pair<int, std::string>> items_;
};

int main() {
    nest_tree n("RosettaCode");
    auto& child1 = n.add_child("rocks");
    auto& child2 = n.add_child("mocks");
    child1.add_child("code");
    child1.add_child("comparison");
    child1.add_child("wiki");
    child2.add_child("trolling");

    std::cout << "Start Nest format:\n";
    std::cout << n.pprint(0, 0) << '\n';

    indent_tree i(n);
    std::cout << "\n... To Indent format:\n";
    i.print(std::cout);

    nest_tree n2(i.to_nest());
    std::cout << "\n... To Nest format:\n";
    std::cout << n2.pprint(0, 0) << '\n';

    if (!n.equals(n2))
        std::cout << "Whoops round-trip issues\n";

    return 0;
}
