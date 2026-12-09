// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <map>
#include <set>

template<typename Goal>
class topological_sorter {
protected:
    struct relations {
        std::size_t dependencies;
        std::set<Goal> dependents;
    };
    std::map<Goal, relations> map;
public:
    void add_goal(Goal const &goal) {
        map[goal];
    }
    void add_dependency(Goal const &goal, Goal const &dependency) {
        if (dependency == goal)
            return;
        auto &dependents = map[dependency].dependents;
        if (dependents.find(goal) == dependents.end()) {
            dependents.insert(goal);
            ++map[goal].dependencies;
        }
    }
    template<typename Container>
    void add_dependencies(Goal const &goal, Container const &dependencies) {
        for (auto const &dependency : dependencies)
            add_dependency(goal, dependency);
    }
    template<typename ResultContainer, typename CyclicContainer>
    void destructive_sort(ResultContainer &sorted, CyclicContainer &unsortable) {
        sorted.clear();
        unsortable.clear();
        for (auto const &lookup : map) {
            auto const &goal = lookup.first;
            auto const &relations = lookup.second;
            if (relations.dependencies == 0)
                sorted.push_back(goal);
        }
        for (std::size_t index = 0; index < sorted.size(); ++index)
            for (auto const &goal : map[sorted[index]].dependents)
                if (--map[goal].dependencies == 0)
                    sorted.push_back(goal);
        for (auto const &lookup : map) {
            auto const &goal = lookup.first;
            auto const &relations = lookup.second;
            if (relations.dependencies != 0)
                unsortable.push_back(goal);
        }
    }
    template<typename ResultContainer, typename CyclicContainer>
    void sort(ResultContainer &sorted, CyclicContainer &unsortable) {
        topological_sorter<Goal> temporary = *this;
        temporary.destructive_sort(sorted, unsortable);
    }
    void clear() {
        map.clear();
    }
};

/*
 Example usage with text strings
 */

#include <algorithm>
#include <sstream>
#include <iostream>
#include <string>
#include <vector>

using namespace std;

// Returns false when the dependencies cannot be ordered; otherwise (and when show is set)
// prints the sorted goals grouped into dependency levels, each level alphabetical.
bool display_results(string const &input, bool show) {
    topological_sorter<string> sorter;
    vector<string> sorted, unsortable;
    map<string, set<string>> deps;
    stringstream lines(input);
    string line;
    while (getline(lines, line)) {
        stringstream buffer(line);
        string goal, dependency;
        buffer >> goal;
        sorter.add_goal(goal);
        while (buffer >> dependency) {
            sorter.add_dependency(goal, dependency);
            if (dependency != goal) deps[goal].insert(dependency);
        }
    }
    sorter.destructive_sort(sorted, unsortable);
    if (unsortable.size() != 0)
        return false;
    if (show) {
        // the sorted order is topological, so every dependency already has a level
        map<string, int> level;
        map<int, vector<string>> by_level;
        for (auto const &goal : sorted) {
            int l = 1;
            for (auto const &d : deps[goal]) l = max(l, level[d] + 1);
            level[goal] = l;
            by_level[l].push_back(goal);
        }
        for (auto &entry : by_level) {
            sort(entry.second.begin(), entry.second.end());
            cout << entry.first << ":";
            for (auto const &goal : entry.second) cout << " " << goal;
            cout << endl;
        }
    }
    return true;
}

string example(string const &dw01_extra) {
    return "des_system_lib   std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee\n"
           "dw01             ieee dw01 dware gtech " + dw01_extra + "\n"
           "dw02             ieee dw02 dware\n"
           "dw03             std synopsys dware dw03 dw02 dw01 ieee gtech\n"
           "dw04             dw04 ieee dw01 dware gtech\n"
           "dw05             dw05 ieee dware\n"
           "dw06             dw06 ieee dware\n"
           "dw07             ieee dware\n"
           "dware            ieee dware\n"
           "gtech            ieee gtech\n"
           "ramlib           std ieee\n"
           "std_cell_lib     ieee std_cell_lib\n"
           "synopsys";
}

int main() {
    cout << "Compile order, one dependency level per line:" << endl;
    display_results(example(""), true);
    cout << endl << "With dw04 added to the dependencies of dw01:" << endl;
    cout << (display_results(example("dw04"), false) ? "orderable" : "unorderable: dependency cycle detected") << endl;
}
