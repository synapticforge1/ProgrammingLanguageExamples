// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iomanip>
#include <iostream>
#include <string>
#include <utility>
#include <vector>

// a vector of pairs keeps the best-first order of the test data (the RC code used a std::map)
typedef std::vector<std::pair<std::string, int>> Map;
typedef Map::value_type MapEntry;

static void line(int rank, int value, const std::string& name) {
    std::cout << "  " << std::setw(3) << rank << ", [" << value << ", '" << name << "']" << std::endl;
}

void standardRank(const Map& scores) {
    std::cout << "\nscRank:" << std::endl;

    std::vector<int> list;
    for (auto& elem : scores) {
        list.push_back(elem.second);
    }
    std::sort(list.begin(), list.end(), std::greater<int>{});
    list.erase(std::unique(list.begin(), list.end()), list.end());

    int rank = 1;
    for (auto value : list) {
        int temp = rank;
        for (auto& e : scores) {
            if (e.second == value) {
                line(temp, value, e.first);
                rank++;
            }
        }
    }
}

void modifiedRank(const Map& scores) {
    std::cout << "\nmcRank:" << std::endl;

    std::vector<int> list;
    for (auto& elem : scores) {
        list.push_back(elem.second);
    }
    std::sort(list.begin(), list.end(), std::greater<int>{});
    list.erase(std::unique(list.begin(), list.end()), list.end());

    int rank = 0;
    for (auto value : list) {
        rank += std::count_if(scores.begin(), scores.end(), [value](const MapEntry& e) { return e.second == value; });
        for (auto& e : scores) {
            if (e.second == value) {
                line(rank, value, e.first);
            }
        }
    }
}

void denseRank(const Map& scores) {
    std::cout << "\ndRank:" << std::endl;

    std::vector<int> list;
    for (auto& elem : scores) {
        list.push_back(elem.second);
    }
    std::sort(list.begin(), list.end(), std::greater<int>{});
    list.erase(std::unique(list.begin(), list.end()), list.end());

    int rank = 1;
    for (auto value : list) {
        for (auto& e : scores) {
            if (e.second == value) {
                line(rank, value, e.first);
            }
        }
        rank++;
    }
}

void ordinalRank(const Map& scores) {
    std::cout << "\noRank:" << std::endl;

    std::vector<int> list;
    for (auto& elem : scores) {
        list.push_back(elem.second);
    }
    std::sort(list.begin(), list.end(), std::greater<int>{});
    list.erase(std::unique(list.begin(), list.end()), list.end());

    int rank = 1;
    for (auto value : list) {
        for (auto& e : scores) {
            if (e.second == value) {
                line(rank++, value, e.first);
            }
        }
    }
}

void fractionalRank(const Map& scores) {
    std::cout << "\nfRank:" << std::endl;

    std::vector<int> list;
    for (auto& elem : scores) {
        list.push_back(elem.second);
    }
    std::sort(list.begin(), list.end(), std::greater<int>{});
    list.erase(std::unique(list.begin(), list.end()), list.end());

    int rank = 0;
    for (auto value : list) {
        double avg = 0.0;
        int cnt = 0;

        for (auto& e : scores) {
            if (e.second == value) {
                rank++;
                cnt++;
                avg += rank;
            }
        }
        avg /= cnt;

        for (auto& e : scores) {
            if (e.second == value) {
                std::cout << "  " << std::setprecision(1) << std::fixed << avg << ", [" << value << ", '" << e.first << "']" << std::endl;
            }
        }
    }
}

int main() {
    using namespace std;

    Map scores{
        {"Solomon", 44},
        {"Jason", 42},
        {"Errol", 42},
        {"Garry", 41},
        {"Bernard", 41},
        {"Barry", 41},
        {"Stephen", 39}
    };

    cout << "\nScores to be ranked (best first):" << endl;
    for (auto& e : scores) cout << "        " << e.second << " " << e.first << endl;

    standardRank(scores);
    modifiedRank(scores);
    denseRank(scores);
    ordinalRank(scores);
    fractionalRank(scores);

    return 0;
}
