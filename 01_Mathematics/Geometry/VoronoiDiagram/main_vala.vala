// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
uint64 state = 1;

int next_value(int limit) {
    state = state * 48271 % 2147483647;
    return (int) (state % (uint64) limit);
}

void main() {
    const int W = 60;
    const int H = 60;
    const int N = 12;
    int[] nx = new int[N];
    int[] ny = new int[N];
    int[] nr = new int[N];
    int[] ng = new int[N];
    int[] nb = new int[N];
    for (int i = 0; i < N; i++) {
        nx[i] = next_value(W);
        ny[i] = next_value(H);
        nr[i] = next_value(256);
        ng[i] = next_value(256);
        nb[i] = next_value(256);
    }
    var sb = new StringBuilder("P3\n%d %d\n255\n".printf(W, H));
    for (int y = 0; y < H; y++) {
        for (int x = 0; x < W; x++) {
            int dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y);
            int j = 0;
            for (int i = 1; i < N; i++) {
                int d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y);
                if (d < dmin) {
                    dmin = d;
                    j = i;
                }
            }
            if (x > 0) sb.append_c(' ');
            sb.append("%d %d %d".printf(nr[j], ng[j], nb[j]));
        }
        sb.append_c('\n');
    }
    try {
        FileUtils.set_contents("voronoi.ppm", sb.str);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    print("Wrote voronoi.ppm with %d sites\n", N);
}
