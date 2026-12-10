// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Adapted from the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and order. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

public class Main {
    public static <T> List<List<T>> powerset(Collection<T> list) {
        List<List<T>> ps = new ArrayList<List<T>>();
        ps.add(new ArrayList<T>());   // add the empty set

        // for every item in the original list
        for (T item : list) {
            System.out.println(String.format("r: %-55s e: %s", ps, item));
            List<List<T>> newPs = new ArrayList<List<T>>(ps);

            for (List<T> subset : ps) {
                // the subsets appended with the current item
                List<T> newSubset = new ArrayList<T>(subset);
                newSubset.add(item);
                newPs.add(newSubset);
            }
            ps = newPs;
        }
        return ps;
    }

    public static void main(String[] args) {
        List<Integer> s = List.of(0, 1, 2, 3);
        List<List<Integer>> ps = powerset(s);
        System.out.println("\npowersetlist(" + s + ") =\n  " + ps);
    }
}
