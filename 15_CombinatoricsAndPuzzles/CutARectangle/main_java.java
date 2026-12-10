// Rosetta Code: Cut a rectangle - https://rosettacode.org/wiki/Cut_a_rectangle
// Transliterated from main_c.c (the Rosetta Code Java solution lists the cuts by brute force and cannot count the shared sizes). Task text: GFDL 1.3. See ATTRIBUTION.md.
public class Main {
    static byte[] grid;
    static int w, h, len;
    static long cnt;
    static int[] next = new int[4];
    static final int[][] dir = {{0, -1}, {-1, 0}, {0, 1}, {1, 0}};

    static void walk(int y, int x) {
        if (y == 0 || y == h || x == 0 || x == w) {
            cnt += 2;
            return;
        }

        int t = y * (w + 1) + x;
        grid[t]++;
        grid[len - t]++;

        for (int i = 0; i < 4; i++)
            if (grid[t + next[i]] == 0)
                walk(y + dir[i][0], x + dir[i][1]);

        grid[t]--;
        grid[len - t]--;
    }

    static long solve(int hh, int ww, boolean recur) {
        h = hh;
        w = ww;

        if ((h & 1) != 0) { int t = w; w = h; h = t; }
        if ((h & 1) != 0) return 0;
        if (w == 1) return 1;
        if (w == 2) return h;
        if (h == 2) return w;

        int cy = h / 2, cx = w / 2;

        len = (h + 1) * (w + 1);
        grid = new byte[len];
        len--;

        next[0] = -1;
        next[1] = -w - 1;
        next[2] = 1;
        next[3] = w + 1;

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
        else if ((w & 1) == 0 && recur)
            solve(w, h, false);

        return cnt;
    }

    public static void main(String[] args) {
        for (int y = 1; y <= 9; y++)
            for (int x = 1; x <= y; x++)
                if ((x & 1) == 0 || (y & 1) == 0)
                    System.out.println(y + " x " + x + ": " + solve(y, x, true));
    }
}
