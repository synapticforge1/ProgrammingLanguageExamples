// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output: double instead of float, vertices rounded to 14 significant digits (snprintf %.14g, D74), and plot.svg written (D16). See ATTRIBUTION.md.
#include <cmath>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <span>
#include <string>
#include <vector>

struct vec2 {
    double x = 0.0, y = 0.0;

    constexpr vec2 operator+(vec2 other) const {
        return vec2{x + other.x, y + other.y};
    }

    constexpr vec2 operator-(vec2 other) const {
        return vec2{x - other.x, y - other.y};
    }
};

constexpr vec2 operator*(vec2 a, double b) { return vec2{a.x * b, a.y * b}; }

constexpr double dot(vec2 a, vec2 b) { return a.x * b.x + a.y * b.y; }

constexpr double cross(vec2 a, vec2 b) { return a.x * b.y - b.x * a.y; }

// check if a point is on the LEFT side of an edge
constexpr bool is_inside(vec2 point, vec2 a, vec2 b) {
    return (cross(a - b, point) + cross(b, a)) < 0.0;
}

// calculate intersection point
constexpr vec2 intersection(vec2 a1, vec2 a2, vec2 b1, vec2 b2) {
    return ((b1 - b2) * cross(a1, a2) - (a1 - a2) * cross(b1, b2)) *
           (1.0 / cross(a1 - a2, b1 - b2));
}

// Sutherland-Hodgman clipping
std::vector<vec2> suther_land_hodgman(
    std::span<vec2 const> subject_polygon, std::span<vec2 const> clip_polygon) {
    if (clip_polygon.empty() || subject_polygon.empty()) {
        return {};
    }

    std::vector<vec2> ring{subject_polygon.begin(), subject_polygon.end()};

    vec2 p1 = clip_polygon[clip_polygon.size() - 1];

    std::vector<vec2> input;

    for (vec2 p2 : clip_polygon) {
        input.clear();
        input.insert(input.end(), ring.begin(), ring.end());
        vec2 s = input[input.size() - 1];

        ring.clear();

        for (vec2 e : input) {
            if (is_inside(e, p1, p2)) {
                if (!is_inside(s, p1, p2)) {
                    ring.push_back(intersection(p1, p2, s, e));
                }

                ring.push_back(e);
            } else if (is_inside(s, p1, p2)) {
                ring.push_back(intersection(p1, p2, s, e));
            }

            s = e;
        }

        p1 = p2;
    }

    return ring;
}

// %.14g (exact rounding, ties to even), plus ".0" on a whole number (Python's repr)
std::string fmt(double x) {
    char buf[64];
    std::snprintf(buf, sizeof buf, "%.14g", x);
    std::string s = buf;
    if (s.find('.') == std::string::npos && s.find('e') == std::string::npos)
        s += ".0";
    return s;
}

// hundredths as an integer, so every language writes the same text: 116.67
std::string svg_path(std::span<vec2 const> pts) {
    std::string out;
    char buf[64];
    for (size_t i = 0; i < pts.size(); i++) {
        long x = (long)std::floor(pts[i].x * 100 + 0.5), y = (long)std::floor(pts[i].y * 100 + 0.5);
        std::snprintf(buf, sizeof buf, "%c %ld.%02ld %ld.%02ld ", i ? 'L' : 'M', x / 100, x % 100, y / 100, y % 100);
        out += buf;
    }
    return out + "Z";
}

int main() {
    // subject polygon
    vec2 subject_polygon[] = {{50, 150},  {200, 50},  {350, 150},
                              {350, 300}, {250, 300}, {200, 250},
                              {150, 350}, {100, 250}, {100, 200}};

    // clipping polygon
    vec2 clip_polygon[] = {{100, 100}, {300, 100}, {300, 300}, {100, 300}};

    // apply clipping
    std::vector<vec2> clipped_polygon =
        suther_land_hodgman(subject_polygon, clip_polygon);

    // print clipped polygon points
    std::cout << "Clipped polygon:" << std::endl;
    for (vec2 p : clipped_polygon) {
        std::cout << "(" << fmt(p.x) << ", " << fmt(p.y) << ")" << std::endl;
    }

    std::ofstream svg("plot.svg", std::ios::binary);
    svg << "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n"
        << "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n"
        << "<path d=\"" << svg_path(subject_polygon) << "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n"
        << "<path d=\"" << svg_path(clip_polygon) << "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n"
        << "<path d=\"" << svg_path(clipped_polygon) << "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n"
        << "</svg>\n";
    svg.close();
    std::cout << "Wrote plot.svg" << std::endl;

    return EXIT_SUCCESS;
}
