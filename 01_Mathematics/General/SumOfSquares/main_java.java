// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.List;
import java.util.function.Function;

public class Main {
    public static void main(final String[] args) {
        int sum = 0;
        int[] nums = {1, 2, 3, 4, 5};
        for (int i : nums)
            sum += i * i;
        System.out.println(sum);

        Function<List<Integer>, Integer> sumOfSquares = list -> list.stream().mapToInt(i -> i * i).sum();
        System.out.println(sumOfSquares.apply(List.of(1, 2, 3, 4, 5)));
        System.out.println(java.util.Arrays.stream(nums).map(i -> i * i).sum());
        System.out.println(sumOfSquares.apply(List.of()));
    }
}
