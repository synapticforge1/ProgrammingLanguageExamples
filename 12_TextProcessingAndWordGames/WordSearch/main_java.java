// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Main {
    static final int[][] DIRS = {{1, 0}, {0, 1}, {1, 1}, {1, -1}, {-1, 0}, {0, -1}, {-1, -1}, {-1, 1}};
    static final int N_ROWS = 10;
    static final int N_COLS = 10;
    static final int GRID_SIZE = N_ROWS * N_COLS;
    static final int MIN_WORDS = 25;

    // Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
    static int state = 12345;

    // Next pseudo-random integer in 0..n-1.
    static int rnd(int n) {
        state = state * 1664525 + 1013904223;
        return (int) ((((long) state & 0xFFFFFFFFL) >> 8) % n);
    }

    static void shuffle(List<String> a) {
        for (int i = a.size() - 1; i > 0; i--) {
            int j = rnd(i + 1);
            Collections.swap(a, i, j);
        }
    }

    static class Grid {
        int numAttempts;
        char[][] cells = new char[N_ROWS][N_COLS];
        List<String> solutions = new ArrayList<>();

        Grid() {
            for (char[] row : cells) java.util.Arrays.fill(row, ' ');
        }
    }

    public static void main(String[] args) {
        printResult(createWordSearch(readWords("rsc/unixdict.txt")));
    }

    static List<String> readWords(String filename) {
        List<String> words = new ArrayList<>();
        try {
            for (String line : Files.readAllLines(Paths.get(filename))) {
                String s = line.trim().toLowerCase();
                if (s.matches("[a-z]{3," + Math.max(N_ROWS, N_COLS) + "}")) words.add(s);
            }
        } catch (IOException e) {
            throw new RuntimeException(e);
        }
        return words;
    }

    static Grid createWordSearch(List<String> words) {
        Grid grid = null;
        int numAttempts = 0;

        outer:
        while (++numAttempts <= 100) {
            shuffle(words);

            grid = new Grid();
            int messageLen = placeMessage(grid, "Rosetta Code");
            int target = GRID_SIZE - messageLen;

            int cellsFilled = 0;
            for (String word : words) {
                cellsFilled += tryPlaceWord(grid, word);
                if (cellsFilled == target) {
                    if (grid.solutions.size() >= MIN_WORDS) {
                        grid.numAttempts = numAttempts;
                        break outer;
                    } else break; // grid is full but we didn't pack enough words, start over
                }
            }
        }
        return grid;
    }

    static int placeMessage(Grid grid, String msg) {
        msg = msg.toUpperCase().replaceAll("[^A-Z]", "");

        int messageLen = msg.length();
        if (messageLen > 0 && messageLen < GRID_SIZE) {
            int gapSize = GRID_SIZE / messageLen;

            for (int i = 0; i < messageLen; i++) {
                int pos = i * gapSize + rnd(gapSize + 1);
                grid.cells[pos / N_COLS][pos % N_COLS] = msg.charAt(i);
            }
            return messageLen;
        }
        return 0;
    }

    static int tryPlaceWord(Grid grid, String word) {
        int randDir = rnd(DIRS.length);
        int randPos = rnd(GRID_SIZE);

        for (int d = 0; d < DIRS.length; d++) {
            int dir = (d + randDir) % DIRS.length;

            for (int p = 0; p < GRID_SIZE; p++) {
                int pos = (p + randPos) % GRID_SIZE;

                int lettersPlaced = tryLocation(grid, word, dir, pos);
                if (lettersPlaced > 0) return lettersPlaced;
            }
        }
        return 0;
    }

    static int tryLocation(Grid grid, String word, int dir, int pos) {
        int r = pos / N_COLS;
        int c = pos % N_COLS;
        int len = word.length();

        // check bounds
        if ((DIRS[dir][0] == 1 && (len + c) > N_COLS)
                || (DIRS[dir][0] == -1 && (len - 1) > c)
                || (DIRS[dir][1] == 1 && (len + r) > N_ROWS)
                || (DIRS[dir][1] == -1 && (len - 1) > r))
            return 0;

        int rr, cc, i, overlaps = 0;

        // check cells
        for (i = 0, rr = r, cc = c; i < len; i++) {
            if (grid.cells[rr][cc] != ' ' && grid.cells[rr][cc] != word.charAt(i)) return 0;
            cc += DIRS[dir][0];
            rr += DIRS[dir][1];
        }

        // place
        for (i = 0, rr = r, cc = c; i < len; i++) {
            if (grid.cells[rr][cc] == word.charAt(i)) overlaps++;
            else grid.cells[rr][cc] = word.charAt(i);

            if (i < len - 1) {
                cc += DIRS[dir][0];
                rr += DIRS[dir][1];
            }
        }

        int lettersPlaced = len - overlaps;
        if (lettersPlaced > 0) {
            grid.solutions.add(String.format("%-10s (%d,%d)(%d,%d)", word, c, r, cc, rr));
        }
        return lettersPlaced;
    }

    static void printResult(Grid grid) {
        if (grid == null || grid.numAttempts == 0) {
            System.out.println("No grid to display");
            return;
        }
        int size = grid.solutions.size();

        System.out.println("Attempts: " + grid.numAttempts);
        System.out.println("Number of words: " + size);

        System.out.println("\n     0  1  2  3  4  5  6  7  8  9\n");
        for (int r = 0; r < N_ROWS; r++) {
            System.out.printf("%d   ", r);
            for (int c = 0; c < N_COLS; c++) System.out.printf(" %c ", grid.cells[r][c]);
            System.out.println();
        }
        System.out.println();

        for (int i = 0; i < size - 1; i += 2) {
            System.out.printf("%s   %s%n", grid.solutions.get(i), grid.solutions.get(i + 1));
        }
        if (size % 2 == 1) System.out.println(grid.solutions.get(size - 1));
    }
}
