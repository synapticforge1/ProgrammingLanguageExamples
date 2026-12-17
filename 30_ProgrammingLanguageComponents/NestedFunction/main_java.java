// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.Function;

public class Main {

    static String makeList(String separator) {
        AtomicInteger counter = new AtomicInteger(1);

        Function<String, String> makeItem = item -> counter.getAndIncrement() + separator + item + "\n";

        return makeItem.apply("first") + makeItem.apply("second") + makeItem.apply("third");
    }

    public static void main(String[] args) {
        System.out.print(makeList(". "));
    }
}
