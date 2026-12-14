// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.*;
import java.util.stream.*;

public class Main {

    public static void main(String[] args) {

        Object[] data = {1, 2, 3, "a", "b", "c", 2, 3, 4, "b", "c", "d"};
        System.out.println(Arrays.stream(data).distinct()
            .map(o -> o instanceof String ? "'" + o + "'" : o.toString())
            .collect(Collectors.joining(", ", "[", "]")));
    }
}
