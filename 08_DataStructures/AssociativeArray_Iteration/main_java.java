// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added (LinkedHashMap keeps insertion order). See ATTRIBUTION.md.
import java.util.LinkedHashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) {
        Map<String, Integer> map = new LinkedHashMap<>();
        map.put("hello", 13);
        map.put("world", 31);
        map.put("!", 71);

        // iterating over key-value pairs:
        map.forEach((k, v) -> {
            System.out.printf("key = %s, value = %s%n", k, v);
        });

        // iterating over keys:
        map.keySet().forEach(k -> System.out.printf("key = %s%n", k));
        for (String key : map.keySet())
            System.out.printf("key = %s%n", key);

        // iterating over values:
        map.values().forEach(v -> System.out.printf("value = %s%n", v));
    }
}
