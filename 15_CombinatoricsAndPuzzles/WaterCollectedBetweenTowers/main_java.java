// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;

public class Main {
    // The Rosetta Code method: fill the chart row by row, counting the gaps between towers.
    static int waterUnits(int[] tower) {
        int[] tea = tower.clone();
        int rht, wu = 0, bof;
        do {
            for (rht = tea.length - 1; rht >= 0; rht--) {
                if (tea[rht] > 0) {
                    break;
                }
            }
            if (rht < 0) {
                break;
            }
            bof = 0;
            for (int col = 0; col <= rht; col++) {
                if (tea[col] > 0) {
                    tea[col]--;
                    bof += 1;
                } else if (bof > 0) {
                    wu++;
                }
            }
            if (bof < 2) {
                break;
            }
        } while (true);
        return wu;
    }

    static void show(int[] tower) {
        int n = tower.length;
        int[] highestLeft = new int[n];
        int[] highestRight = new int[n];
        int[] waterLevel = new int[n];
        for (int i = 0; i < n; i++) {
            for (int k = 0; k < i; k++) highestLeft[i] = Math.max(highestLeft[i], tower[k]);
            for (int k = i + 1; k < n; k++) highestRight[i] = Math.max(highestRight[i], tower[k]);
            waterLevel[i] = Math.max(Math.min(highestLeft[i], highestRight[i]) - tower[i], 0);
        }
        System.out.println("highest_left:   " + Arrays.toString(highestLeft));
        System.out.println("highest_right:  " + Arrays.toString(highestRight));
        System.out.println("water_level:    " + Arrays.toString(waterLevel));
        System.out.println("tower_level:    " + Arrays.toString(tower));
        System.out.println("total_water:    " + waterUnits(tower));
        System.out.println();
    }

    public static void main(String[] args) {
        int[][] tba = new int[][]{
            new int[]{1, 5, 3, 7, 2},
            new int[]{5, 3, 7, 2, 6, 4, 5, 9, 1, 2},
            new int[]{2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1},
            new int[]{5, 5, 5, 5},
            new int[]{5, 6, 7, 8},
            new int[]{8, 7, 7, 6},
            new int[]{6, 7, 10, 7, 6}
        };
        for (int[] tea : tba) {
            show(tea);
        }
    }
}
