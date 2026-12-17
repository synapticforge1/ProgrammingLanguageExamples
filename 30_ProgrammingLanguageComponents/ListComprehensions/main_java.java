// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Triples1 is the RC stream solution (RC's range(1, n) is half-open; it is widened to n + 1 so (12, 16, 20) is found);
// Triples2 (explicit flatMap) and Triples3 (filter a product) are added.
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;
import static java.util.function.Function.identity;
import static java.util.stream.Collectors.toList;
import static java.util.stream.IntStream.range;

public class Main {
    public static void main(String... args) {
        show("Triples1", run(20));

        int n = 20;
        show("Triples2", range(1, n + 1).boxed().flatMap(x ->
                range(x, n + 1).boxed().flatMap(y ->
                range(y, n + 1).boxed().flatMap(z ->
                    x * x + y * y == z * z ? java.util.stream.Stream.of(Arrays.asList(x, y, z)) : java.util.stream.Stream.<List<Integer>>empty())))
                .collect(toList()));

        show("Triples3", range(1, n + 1).boxed().flatMap(a ->
                range(1, n + 1).boxed().flatMap(b ->
                range(1, n + 1).mapToObj(c -> new Integer[]{a, b, c})))
                .filter(t -> t[0] * t[0] + t[1] * t[1] == t[2] * t[2] && t[0] <= t[1] && t[1] <= t[2])
                .map(Arrays::asList).collect(toList()));
    }

    static void show(String label, List<List<Integer>> ts) {
        System.out.println(label + ": [" + ts.stream()
                .map(t -> "(" + t.get(0) + ", " + t.get(1) + ", " + t.get(2) + ")")
                .collect(Collectors.joining(", ")) + "]");
    }

    static List<List<Integer>> run(int n) {
        return
            // Here comes the list comprehension bit
            // input stream - bit clunky
            range(1, n + 1).mapToObj(
                x -> range(x, n + 1).mapToObj(
                    y -> range(y, n + 1).mapToObj(
                        z -> new Integer[]{x, y, z}
                    )
                )
            )
                .flatMap(identity())
                .flatMap(identity())
                // predicate
                .filter(a -> a[0]*a[0] + a[1]*a[1] == a[2]*a[2])
                // output expression
                .map(Arrays::asList)
                // the result is a list
                .collect(toList())
        ;
    }
}
