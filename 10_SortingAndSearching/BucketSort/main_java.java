// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.stream.Collectors;

public class Main {
    static void insertionSort(List<Double> bucket) {
        for (int i = 1; i < bucket.size(); i++) {
            double value = bucket.get(i);
            int j = i - 1;
            while (j >= 0 && value < bucket.get(j)) {
                bucket.set(j + 1, bucket.get(j));
                j--;
            }
            bucket.set(j + 1, value);
        }
    }

    static List<Double> bucketSort(List<Double> input) {
        // Find the maximum value; it and the length of the list decide which value goes into which bucket
        int n = input.size();
        double size = Collections.max(input) / n;

        // Create n empty buckets
        List<List<Double>> buckets = new ArrayList<>();
        for (int x = 0; x < n; x++) buckets.add(new ArrayList<>());

        // Put the values into the buckets based on the size
        for (double x : input) {
            int j = (int) (x / size);
            buckets.get(j != n ? j : n - 1).add(x);
        }

        // Sort the values within each bucket
        for (List<Double> bucket : buckets) insertionSort(bucket);

        // Join the sorted buckets into a single list
        List<Double> output = new ArrayList<>();
        for (List<Double> bucket : buckets) output.addAll(bucket);
        return output;
    }

    static String text(List<Double> numbers) {
        return numbers.stream().map(x -> String.format(Locale.ROOT, "%.2f", x))
                .collect(Collectors.joining(", ", "[", "]"));
    }

    public static void main(String[] args) {
        // The numbers must be 0 or more, with at least one above 0
        List<List<Double>> lists = List.of(
                List.of(1.20, 0.22, 0.43, 0.36, 0.39, 0.27),
                List.of(29.0, 3.0, 11.5, 7.0, 3.0, 50.0, 18.25, 25.0, 0.0, 7.0));
        for (List<Double> input : lists) {
            System.out.println("ORIGINAL LIST:");
            System.out.println(text(input));
            System.out.println("SORTED LIST:");
            System.out.println(text(bucketSort(input)));
        }
    }
}
