// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (the Rosetta Code C++ solution draws its own anti-aliased image with floating-point distances and its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
#include <cstdio>
#include <cstdint>

constexpr int W = 60, H = 60, N = 12;

static uint64_t state = 1;

static int next_value(int limit) {
    state = state * 48271ULL % 2147483647ULL;
    return static_cast<int>(state % static_cast<uint64_t>(limit));
}

int main() {
    int nx[N], ny[N], nr[N], ng[N], nb[N];
    for (int i = 0; i < N; i++) {
        nx[i] = next_value(W);
        ny[i] = next_value(H);
        nr[i] = next_value(256);
        ng[i] = next_value(256);
        nb[i] = next_value(256);
    }
    FILE *f = std::fopen("voronoi.ppm", "wb");
    if (!f) return 1;
    std::fprintf(f, "P3\n%d %d\n255\n", W, H);
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) {
            int dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y);
            int j = 0;
            for (int i = 1; i < N; i++) {
                int d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y);
                if (d < dmin) { dmin = d; j = i; }
            }
            if (x) std::fputc(' ', f);
            std::fprintf(f, "%d %d %d", nr[j], ng[j], nb[j]);
        }
        std::fputc('\n', f);
    }
    std::fclose(f);
    std::printf("Wrote voronoi.ppm with %d sites\n", N);
    return 0;
}
