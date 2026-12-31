// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (the Rosetta Code Java solution draws its own anti-aliased image with floating-point distances and its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public class Main {
    static final int W = 60, H = 60, N = 12;
    static long state = 1;

    static int nextValue(int limit) {
        state = state * 48271L % 2147483647L;
        return (int) (state % limit);
    }

    public static void main(String[] args) throws IOException {
        int[] nx = new int[N], ny = new int[N], nr = new int[N], ng = new int[N], nb = new int[N];
        for (int i = 0; i < N; i++) {
            nx[i] = nextValue(W);
            ny[i] = nextValue(H);
            nr[i] = nextValue(256);
            ng[i] = nextValue(256);
            nb[i] = nextValue(256);
        }
        StringBuilder sb = new StringBuilder();
        sb.append("P3\n").append(W).append(' ').append(H).append("\n255\n");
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
                if (x > 0) sb.append(' ');
                sb.append(nr[j]).append(' ').append(ng[j]).append(' ').append(nb[j]);
            }
            sb.append('\n');
        }
        Files.write(Path.of("voronoi.ppm"), sb.toString().getBytes(StandardCharsets.UTF_8));
        System.out.println("Wrote voronoi.ppm with " + N + " sites");
    }
}
