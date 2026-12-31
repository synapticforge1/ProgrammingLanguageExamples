// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Transliterated from main_go.go (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
#include <algorithm>
#include <array>
#include <cmath>
#include <fstream>
#include <print>
#include <span>
#include <string>
#include <utility>
#include <vector>

long long state = 1;

long long next_state() {
    state = state * 48271 % 2147483647;
    return state;
}

double rand_float() { return next_state() / 2147483647.0; }

int rand_int(int n) { return static_cast<int>(next_state() % n); }

double gauss(double mean, int stdv) {
    long long total = 0;
    for (int i = 0; i < 12; i++) total += next_state();
    return mean + stdv * (total / 2147483647.0 - 6);
}

double to_grid(double v) { return std::floor(v * 16 + 0.5) / 16; }

struct R2 {
    double x = 0, y = 0;
};

struct R2C : R2 {
    int c = 0;  // cluster number
};

// The index of the nearest mean to a given point, and the distance to it.
std::pair<int, double> nearest(const R2& p, std::span<const R2> mean) {
    int i_min = 0;
    double d_min = std::hypot(p.x - mean[0].x, p.y - mean[0].y);
    for (int i = 1; i < std::ssize(mean); i++) {
        double d = std::hypot(p.x - mean[i].x, p.y - mean[i].y);
        if (d < d_min) {
            d_min = d;
            i_min = i;
        }
    }
    return {i_min, d_min};
}

// The ++ part: generates the initial means for the k-means algorithm.
std::vector<R2> kmpp_seeds(int k, const std::vector<R2C>& data) {
    std::vector<R2> s{data[rand_int(static_cast<int>(data.size()))]};
    std::vector<double> d2(data.size());
    while (std::ssize(s) < k) {
        double sum = 0;
        for (size_t j = 0; j < data.size(); j++) {
            double d_min = nearest(data[j], s).second;
            d2[j] = d_min * d_min;
            sum += d2[j];
        }
        double target = rand_float() * sum;
        size_t j = 0;
        for (sum = d2[0]; sum < target; sum += d2[j]) j++;
        s.push_back(data[j]);
    }
    return s;
}

// The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.
std::pair<std::vector<R2>, std::vector<int>> centroids(int k, const std::vector<R2C>& data) {
    std::vector<R2> mean(k);
    std::vector<int> len(k);
    for (const R2C& p : data) {
        mean[p.c].x += p.x;
        mean[p.c].y += p.y;
        len[p.c]++;
    }
    for (int i = 0; i < k; i++) {
        if (len[i] == 0) continue;
        mean[i].x /= len[i];
        mean[i].y /= len[i];
    }
    return {mean, len};
}

// Lloyd's algorithm
void k_means(std::vector<R2C>& data, const std::vector<R2>& seeds) {
    for (R2C& p : data) p.c = nearest(p, seeds).first;
    int changes;
    do {
        std::vector<R2> mean = centroids(static_cast<int>(seeds.size()), data).first;
        changes = 0;
        for (R2C& p : data) {
            int c_min = nearest(p, mean).first;
            if (c_min != p.c) {
                changes++;
                p.c = c_min;
            }
        }
    } while (changes > 0);
}

void kmpp(int k, std::vector<R2C>& data) { k_means(data, kmpp_seeds(k, data)); }

struct ECParam {
    int k, n_points, x_box, y_box, stdv;
};

// k origin points are picked in a box; the data are normally distributed around them.
std::pair<std::vector<R2>, std::vector<R2C>> gen_ec_data(const ECParam& ec) {
    std::vector<R2> orig;
    std::vector<R2C> data;
    for (int i = 0; i < ec.k; i++) {
        double x = rand_float() * ec.x_box;
        double y = rand_float() * ec.y_box;
        orig.push_back({x, y});
        for (int j = 0; j < ec.n_points / ec.k; j++) {
            double px = to_grid(gauss(x, ec.stdv));
            double py = to_grid(gauss(y, ec.stdv));
            data.push_back({{px, py}, i});
        }
    }
    return {orig, data};
}

void vis(const ECParam& ec, const std::vector<R2C>& data, const std::string& fn) {
    using Color = std::array<int, 3>;
    std::vector<Color> colors(ec.k);
    for (Color& c : colors)
        for (int& v : c) v = rand_int(10);
    int width = ec.x_box + 2 * ec.stdv;
    int height = ec.y_box + 2 * ec.stdv;
    std::vector<Color> im(width * height, Color{9, 9, 9});
    for (const R2C& p : data) {
        int imx = static_cast<int>(std::floor(p.x)) + ec.stdv;
        int imy = static_cast<int>(std::floor(ec.y_box - p.y)) + ec.stdv;
        if (imx >= 0 && imx < width && imy >= 0 && imy < height) im[imy * width + imx] = colors[p.c];
    }
    std::ofstream f(fn, std::ios::binary);
    f << "P3\n" << width << ' ' << height << "\n9\n";
    int checksum = 0;
    for (int i = 0; i < width * height; i++) {
        auto [r, g, b] = im[i];
        f << r << ' ' << g << ' ' << b << ((i + 1) % width == 0 ? '\n' : ' ');
        for (int v : im[i]) checksum = (checksum * 31 + v) % 1000003;
    }
    std::println("Wrote {}: {}x{}, checksum {}", fn, width, height, checksum);
}

int main() {
    ECParam ec{6, 30000, 300, 200, 30};

    auto [origin, data] = gen_ec_data(ec);
    vis(ec, data, "origin.ppm");
    std::println("\nData set origins:\n    x      y");
    for (const R2& o : origin) std::println("{:5.1f}  {:5.1f}", o.x, o.y);

    kmpp(ec.k, data);

    std::println("\nCluster centroids, mean distance from centroid, number of points:");
    std::println("    x      y  distance  points");
    auto [cent, len] = centroids(ec.k, data);
    std::vector<double> dist(ec.k);
    for (const R2C& p : data) dist[p.c] += std::hypot(p.x - cent[p.c].x, p.y - cent[p.c].y);
    for (int i = 0; i < ec.k; i++) {
        double mean = len[i] ? dist[i] / len[i] : 0.0;
        std::println("{:5.1f}  {:5.1f}  {:8.1f}  {:6}", cent[i].x, cent[i].y, mean, len[i]);
    }
    std::println("");
    vis(ec, data, "clusters.ppm");
}
