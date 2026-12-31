// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_py.py (the Rosetta Code C++ solution is a divide-and-conquer search over random points, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution. The points come from the shared minstd generator (state starts at 1,
// state = state * 48271 mod 2147483647; a coordinate is (state mod 100000000) / 1e6, x then y).
#include <cmath>
#include <cstdio>
#include <unordered_map>
#include <utility>
#include <vector>

struct XY {
    double x, y;
    long long key;
};

double distance(const XY& p1, const XY& p2) {
    double dx = p2.x - p1.x, dy = p2.y - p1.y;
    return std::sqrt(dx * dx + dy * dy);
}

bool closest_pair(std::vector<XY> s, XY& r1, XY& r2) {
    if (s.size() < 2) return false;
    const double scale = 100.0;
    double dxi = 0.0;
    for (long long j = 1;; j++) {
        size_t rp = j % s.size();
        XY xi = s[rp];
        dxi = 2 * scale;
        for (size_t p = 0; p < s.size(); p++) {
            if (p != rp) {
                double dq = distance(xi, s[p]);
                if (dq < dxi) dxi = dq;
            }
        }
        double inv_b = 3 / dxi;
        long long mx = (long long)(scale * inv_b) + 1;
        std::unordered_map<long long, int> hm;
        for (auto& p : s) {
            long long key = (long long)(p.x * inv_b) * mx + (long long)(p.y * inv_b);
            p.key = key;
            hm[key]++;
        }
        std::vector<XY> s2;
        long long nx[9] = {-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1};
        for (const auto& p : s) {
            int nn = 0;
            for (long long ofs : nx) {
                auto it = hm.find(p.key + ofs);
                if (it != hm.end()) nn += it->second;
                if (nn > 1) {
                    s2.push_back(p);
                    break;
                }
            }
        }
        if (s2.empty()) break;
        s = s2;
    }
    double inv_b2 = 1 / dxi;
    long long mx2 = (long long)(scale * inv_b2) + 1;
    std::unordered_map<long long, std::vector<int>> hm2;
    for (size_t i = 0; i < s.size(); i++) {
        long long key = (long long)(s[i].x * inv_b2) * mx2 + (long long)(s[i].y * inv_b2);
        s[i].key = key;
        hm2[key].push_back((int)i);
    }
    double min = scale * 2;
    bool found = false;
    long long nx2[9] = {-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1};
    for (size_t ip = 0; ip < s.size(); ip++) {
        for (long long ofs : nx2) {
            auto it = hm2.find(s[ip].key + ofs);
            if (it == hm2.end()) continue;
            for (int iq : it->second) {
                if ((int)ip != iq) {
                    double d1 = distance(s[ip], s[iq]);
                    if (d1 < min) {
                        min = d1;
                        r1 = s[ip];
                        r2 = s[iq];
                        found = true;
                    }
                }
            }
        }
    }
    return found;
}

long long state = 1;

double coord() {
    state = state * 48271 % 2147483647;
    return (double)(state % 100000000) / 1e6;
}

int main() {
    const int n = 20000;
    std::vector<XY> points;
    for (int i = 0; i < n; i++) {
        double x = coord();
        double y = coord();
        points.push_back({x, y, 0});
    }
    XY p1{}, p2{};
    if (closest_pair(points, p1, p2)) {
        std::printf("Point 1: {X: %.6f, Y: %.6f}\n", p1.x, p1.y);
        std::printf("Point 2: {X: %.6f, Y: %.6f}\n", p2.x, p2.y);
        std::printf("Distance: %.10f\n", distance(p1, p2));
    }
    return 0;
}
