// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code C solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
#include <stdio.h>

int main(void) {
    int px[404], py[404], n = 0;
    for (int y = -15; y <= 15; y++)
        for (int x = -15; x <= 15; x++) {
            int r2 = x * x + y * y;
            if (r2 >= 100 && r2 <= 225) { px[n] = x; py[n] = y; n++; }
        }

    int grid[31][31] = {{0}};
    unsigned long long state = 1;
    for (int i = 0; i < 100; i++) {
        state = state * 48271ULL % 2147483647ULL;
        int k = (int)(state % (unsigned long long)n);
        grid[py[k] + 15][px[k] + 15] = 1;
    }

    FILE *f = fopen("circle.ppm", "wb");
    if (!f) return 1;
    fputs("P3\n31 31\n255\n", f);
    int count = 0;
    for (int y = 0; y < 31; y++) {
        for (int x = 0; x < 31; x++) {
            if (x) fputc(' ', f);
            fputs(grid[y][x] ? "255 0 255" : "0 0 0", f);
            count += grid[y][x];
        }
        fputc('\n', f);
    }
    fclose(f);
    printf("Wrote circle.ppm with %d distinct points\n", count);
    return 0;
}
