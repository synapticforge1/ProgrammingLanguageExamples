// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code D solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
import std.stdio;
import std.file : write;
import std.array : appender;

void main() {
    int[404] px, py;
    int n = 0;
    foreach (y; -15 .. 16)
        foreach (x; -15 .. 16) {
            immutable r2 = x * x + y * y;
            if (r2 >= 100 && r2 <= 225) {
                px[n] = x;
                py[n] = y;
                n++;
            }
        }

    int[961] cells;
    ulong state = 1;
    foreach (_; 0 .. 100) {
        state = state * 48271 % 2147483647;
        immutable k = cast(int)(state % n);
        cells[(py[k] + 15) * 31 + (px[k] + 15)] = 1;
    }

    auto b = appender!string();
    b.put("P3\n31 31\n255\n");
    int count = 0;
    foreach (r; 0 .. 31) {
        foreach (c; 0 .. 31) {
            if (c > 0) b.put(" ");
            b.put(cells[r * 31 + c] == 1 ? "255 0 255" : "0 0 0");
            count += cells[r * 31 + c];
        }
        b.put("\n");
    }
    write("circle.ppm", b[]); // raw bytes: keep LF line endings
    writefln("Wrote circle.ppm with %d distinct points", count);
}
