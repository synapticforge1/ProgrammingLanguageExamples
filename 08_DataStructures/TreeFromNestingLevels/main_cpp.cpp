// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by Format().
#include <algorithm>
#include <any>
#include <iostream>
#include <iterator>
#include <string>
#include <vector>

using namespace std;

// Make a tree that is a vector of either values or other trees
vector<any> MakeTree(input_iterator auto first, input_iterator auto last, int depth = 1)
{
    vector<any> tree;
    while (first < last && depth <= *first)
    {
        if(*first == depth)
        {
            // add a single value
            tree.push_back(*first);
            ++first;
        }
        else // (depth < *b)
        {
            // add a subtree
            tree.push_back(MakeTree(first, last, depth + 1));
            first = find(first + 1, last, depth); 
        }
    }
        
    return tree;
}

// The one-line text of an input vector
string ReprInput(const vector<unsigned int>& v)
{
    string s = "[";
    for(size_t i = 0; i < v.size(); i++)
    {
        if(i) s += ", ";
        s += to_string(v[i]);
    }
    return s + "]";
}

// The one-line text of a tree
string Repr(const any& a)
{
    if(a.type() == typeid(unsigned int)) return to_string(any_cast<unsigned int>(a));
    const auto& sub = any_cast<const vector<any>&>(a);
    string s = "[";
    for(size_t i = 0; i < sub.size(); i++)
    {
        if(i) s += ", ";
        s += Repr(sub[i]);
    }
    return s + "]";
}

// pprint's _format with width 9
void Format(const any& a, int indent, int allow, string& out)
{
    string r = Repr(a);
    bool leaf = a.type() == typeid(unsigned int);
    if(leaf || any_cast<const vector<any>&>(a).empty() || (int)r.size() <= 9 - indent - allow)
    {
        out += r;
        return;
    }
    const auto& sub = any_cast<const vector<any>&>(a);
    out += "[";
    for(size_t i = 0; i < sub.size(); i++)
    {
        if(i) out += ",\n" + string(indent + 1, ' ');
        Format(sub[i], indent + 1, i == sub.size() - 1 ? allow + 1 : 1, out);
    }
    out += "]";
}

int main(void) 
{
    auto execises = vector<vector<unsigned int>> {
        {},
        {1, 2, 4},
        {3, 1, 3, 1},
        {1, 2, 3, 1},
        {3, 2, 1, 3},
        {3, 3, 3, 1, 1, 3, 3, 3}
        };
    
    for(const auto& e : execises)
    {
        auto tree = MakeTree(e.begin(), e.end());
        any root = tree;
        cout << ReprInput(e) << " NESTS TO: " << Repr(root) << "\n";
        string text;
        Format(root, 0, 0, text);
        cout << " OR ";
        for(char c : text)
        {
            if(c == '\n') cout << "\n    ";
            else cout << c;
        }
        cout << "\n\n";
    }
}
