// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code C++ solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
#include <cstdio>
#include <fstream>
#include <vector>
#include <utility>

int main() {
    std::vector<std::pair<int, int>> points;
    for (int y = -15; y <= 15; y++)
        for (int x = -15; x <= 15; x++) {
            int r2 = x * x + y * y;
            if (r2 >= 100 && r2 <= 225) points.push_back({x, y});
        }

    int grid[31][31] = {};
    unsigned long long state = 1;
    for (int i = 0; i < 100; i++) {
        state = state * 48271ULL % 2147483647ULL;
        auto [x, y] = points[state % points.size()];
        grid[y + 15][x + 15] = 1;
    }

    std::ofstream f("circle.ppm", std::ios::binary);
    f << "P3\n31 31\n255\n";
    int count = 0;
    for (int y = 0; y < 31; y++) {
        for (int x = 0; x < 31; x++) {
            if (x) f << ' ';
            f << (grid[y][x] ? "255 0 255" : "0 0 0");
            count += grid[y][x];
        }
        f << '\n';
    }
    f.close();
    std::printf("Wrote circle.ppm with %d distinct points\n", count);
    return 0;
}
