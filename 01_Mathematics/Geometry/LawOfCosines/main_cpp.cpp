// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RC's search is kept; each triple is now sorted, the lists are sorted and printed as main_py.py prints them.
#include <algorithm>
#include <cmath>
#include <iostream>
#include <tuple>
#include <vector>

using triple = std::tuple<int, int, int>;

void print_triple(std::ostream& out, const triple& t) {
    out << '(' << std::get<0>(t) << ", " << std::get<1>(t) << ", " << std::get<2>(t) << ')';
}

void print_vector(std::ostream& out, int degrees, std::vector<triple> vec) {
    std::sort(vec.begin(), vec.end());
    out << "  " << (degrees < 100 ? " " : "") << degrees << " degrees has " << vec.size() << " solutions:\n    [";
    for (size_t i = 0; i < vec.size(); ++i) {
        if (i) out << ", ";
        print_triple(out, vec[i]);
    }
    out << "]\n";
}

int isqrt(int n) {
    return static_cast<int>(std::sqrt(n));
}

triple sorted(int a, int b, int c) {
    int t[3] = {a, b, c};
    std::sort(t, t + 3);
    return triple(t[0], t[1], t[2]);
}

int main() {
    const int min = 1, max = 13;
    std::vector<triple> solutions90, solutions60, solutions120;

    for (int a = min; a <= max; ++a) {
        int a2 = a * a;
        for (int b = a; b <= max; ++b) {
            int b2 = b * b, ab = a * b;
            int c2 = a2 + b2;
            int c = isqrt(c2);
            if (c <= max && c * c == c2)
                solutions90.push_back(sorted(a, b, c));
            else {
                c2 = a2 + b2 - ab;
                c = isqrt(c2);
                if (c <= max && c * c == c2)
                    solutions60.push_back(sorted(a, b, c));
                else {
                    c2 = a2 + b2 + ab;
                    c = isqrt(c2);
                    if (c <= max && c * c == c2)
                        solutions120.push_back(sorted(a, b, c));
                }
            }
        }
    }

    std::cout << "Integer triangular triples for sides 1.." << max << ":\n";
    print_vector(std::cout, 90, solutions90);
    print_vector(std::cout, 60, solutions60);
    print_vector(std::cout, 120, solutions120);

    const int max2 = 10000;
    int count = 0;
    for (int a = min; a <= max2; ++a) {
        for (int b = a + 1; b <= max2; ++b) {
            int c2 = a * a + b * b - a * b;
            int c = isqrt(c2);
            if (c <= max2 && c * c == c2)
                ++count;
        }
    }
    std::cout << "Extra credit: " << count << "\n";
    return 0;
}
