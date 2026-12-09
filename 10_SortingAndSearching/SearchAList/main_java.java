// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.List;
import java.util.Arrays;

public class Main {
    public static void main(String[] args) {
        List<String> haystack = Arrays.asList("Zig","Zag","Wally","Ronald","Bush","Krusty","Charlie","Bush","Bozo");

        for (String needle : new String[]{"Washington","Bush"}) {
            int index = haystack.indexOf(needle);
            if (index < 0)
                System.out.println(needle + " is not in haystack");
            else
                System.out.println(index + " " + needle);
        }
    }
}
