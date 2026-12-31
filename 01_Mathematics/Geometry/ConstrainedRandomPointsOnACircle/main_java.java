// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code Java solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) throws IOException {
        List<int[]> points = new ArrayList<>();
        for (int y = -15; y <= 15; y++)
            for (int x = -15; x <= 15; x++) {
                int r2 = x * x + y * y;
                if (r2 >= 100 && r2 <= 225) points.add(new int[]{x, y});
            }

        int[][] grid = new int[31][31];
        long state = 1;
        for (int i = 0; i < 100; i++) {
            state = state * 48271L % 2147483647L;
            int[] p = points.get((int) (state % points.size()));
            grid[p[1] + 15][p[0] + 15] = 1;
        }

        StringBuilder sb = new StringBuilder("P3\n31 31\n255\n");
        int count = 0;
        for (int[] row : grid) {
            for (int x = 0; x < 31; x++) {
                if (x > 0) sb.append(' ');
                sb.append(row[x] == 1 ? "255 0 255" : "0 0 0");
                count += row[x];
            }
            sb.append('\n');
        }
        Files.writeString(Path.of("circle.ppm"), sb.toString());
        System.out.println("Wrote circle.ppm with " + count + " distinct points");
    }
}
