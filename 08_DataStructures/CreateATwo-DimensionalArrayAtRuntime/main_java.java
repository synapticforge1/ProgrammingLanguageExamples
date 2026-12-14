// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added and the input replaced by fixed data. See ATTRIBUTION.md.
public class Main {
  public static void main(String[] args) {
        int nbr1 = 4;  // rows (read with Scanner on the RC page)
        int nbr2 = 5;  // columns

        int[][] array = new int[nbr1][nbr2];
        for (int i = 0; i < nbr1; i++)
            for (int j = 0; j < nbr2; j++)
                array[i][j] = 1 + i + j;

        for (int[] row : array) {
            StringBuilder sb = new StringBuilder("[ ");
            for (int j = 0; j < row.length; j++) {
                if (j > 0) sb.append(", ");
                sb.append(row[j]);
            }
            System.out.println(sb.append(" ]"));
        }
  }
}
