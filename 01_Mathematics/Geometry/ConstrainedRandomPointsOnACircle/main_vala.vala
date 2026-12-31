// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code Vala solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
void main() {
    int[] px = {};
    int[] py = {};
    for (int y = -15; y <= 15; y++) {
        for (int x = -15; x <= 15; x++) {
            int r2 = x * x + y * y;
            if (r2 >= 100 && r2 <= 225) {
                px += x;
                py += y;
            }
        }
    }

    int[] cells = new int[961];
    uint64 state = 1;
    for (int i = 0; i < 100; i++) {
        state = state * 48271 % 2147483647;
        int k = (int) (state % (uint64) px.length);
        cells[(py[k] + 15) * 31 + (px[k] + 15)] = 1;
    }

    var sb = new StringBuilder("P3\n31 31\n255\n");
    int count = 0;
    for (int r = 0; r < 31; r++) {
        for (int c = 0; c < 31; c++) {
            if (c > 0) sb.append_c(' ');
            sb.append(cells[r * 31 + c] == 1 ? "255 0 255" : "0 0 0");
            count += cells[r * 31 + c];
        }
        sb.append_c('\n');
    }
    try {
        FileUtils.set_contents("circle.ppm", sb.str);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    print("Wrote circle.ppm with %d distinct points\n", count);
}
