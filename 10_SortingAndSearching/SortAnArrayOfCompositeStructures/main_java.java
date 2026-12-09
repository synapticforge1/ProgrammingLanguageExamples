// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.Comparator;

public class Main {
    public static class Pair {
        public String name;
        public String value;
        public Pair(String n, String v) {
            name = n;
            value = v;
        }
    }

    public static void main(String[] args) {
        Pair[] pairs = {new Pair("David", "Manager"), new Pair("Alice", "Sales"),
            new Pair("Joanna", "Director"), new Pair("Henry", "Admin"),
            new Pair("Tim", "Sales"), new Pair("Juan", "Admin")};

        sortByName(pairs);
        for (Pair p : pairs) {
            System.out.println(String.format("%-6s : %s", p.name, p.value));
        }
    }

    public static void sortByName(Pair[] pairs) {
        Arrays.sort(pairs, Comparator.comparing(p -> p.name));
    }
}
