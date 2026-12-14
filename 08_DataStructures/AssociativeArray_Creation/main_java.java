// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.LinkedHashMap;
import java.util.Map;

public class Main {
    record Triple(int gold, int silver, int bronze) {}

    public static void main(String[] args) {
        // LinkedHashMap keeps the insertion order
        Map<String, Triple> olympicMedals = new LinkedHashMap<>();
        olympicMedals.put("United States", new Triple(1072, 859, 749));
        olympicMedals.put("Soviet Union", new Triple(473, 376, 355));
        olympicMedals.put("Great Britain", new Triple(246, 276, 284));
        olympicMedals.put("Germany", new Triple(252, 260, 270));

        for (Map.Entry<String, Triple> e : olympicMedals.entrySet()) {
            Triple t = e.getValue();
            System.out.println(e.getKey() + ": Triple(gold=" + t.gold() + ", silver=" + t.silver()
                + ", bronze=" + t.bronze() + ")");
        }
    }
}
