// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_c.c (the Rosetta Code C++ solution lists the cuts by brute force and cannot count the shared sizes). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdio>
#include <vector>

std::vector<unsigned char> grid;
int w, h, len;
unsigned long long cnt;

int nxt[4];
const int dir[4][2] = {{0, -1}, {-1, 0}, {0, 1}, {1, 0}};

void walk(int y, int x) {
    if (!y || y == h || !x || x == w) {
        cnt += 2;
        return;
    }

    int t = y * (w + 1) + x;
    grid[t]++, grid[len - t]++;

    for (int i = 0; i < 4; i++)
        if (!grid[t + nxt[i]])
            walk(y + dir[i][0], x + dir[i][1]);

    grid[t]--, grid[len - t]--;
}

unsigned long long solve(int hh, int ww, bool recur) {
    h = hh, w = ww;

    if (h & 1) std::swap(h, w);
    if (h & 1) return 0;
    if (w == 1) return 1;
    if (w == 2) return h;
    if (h == 2) return w;

    int cy = h / 2, cx = w / 2;

    len = (h + 1) * (w + 1);
    grid.assign(len--, 0);

    nxt[0] = -1;
    nxt[1] = -w - 1;
    nxt[2] = 1;
    nxt[3] = w + 1;

    if (recur) cnt = 0;
    for (int x = cx + 1; x < w; x++) {
        int t = cy * (w + 1) + x;
        grid[t] = 1;
        grid[len - t] = 1;
        walk(cy - 1, x);
    }
    cnt++;

    if (h == w)
        cnt *= 2;
    else if (!(w & 1) && recur)
        solve(w, h, false);

    return cnt;
}

int main() {
    for (int y = 1; y <= 9; y++)
        for (int x = 1; x <= y; x++)
            if (!(x & 1) || !(y & 1))
                std::printf("%d x %d: %llu\n", y, x, solve(y, x, true));
    return 0;
}
