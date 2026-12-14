// Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args) {
        String[][] list1 = {{"a","b","c"}, {"A", "B", "C"}, {"1", "2", "3"}};
        for (int i = 0; i < list1.length; i++) {
            for (String[] lista : list1) {
                System.out.print(lista[i]);
            }
            System.out.println();
        }
    }
}
