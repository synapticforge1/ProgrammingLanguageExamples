// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (the 3x3 int matrix and the output format of main_py.py). See ATTRIBUTION.md.
import java.util.Arrays;
public class Main{
       static void print(String label, int[][] m){
               System.out.println(label + ":");
               for(int[] i:m){//2D arrays are arrays of arrays
                       System.out.println("  " + Arrays.toString(i));
               }
               System.out.println();
       }

       public static void main(String[] args){
               int[][] m = {{1, 2, 3},
                            {4, 5, 6},
                            {7, 8, 9}};
               print("Original", m);
               int[][] ans = new int[m[0].length][m.length];
               for(int rows = 0; rows < m.length; rows++){
                       for(int cols = 0; cols < m[0].length; cols++){
                               ans[cols][rows] = m[rows][cols];
                       }
               }
               print("Transposed", ans);
       }
}
