// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (saved file, Unicode words, ties in first-seen order). See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Main {
    public static void main(String[] args) throws IOException {
        String text = new String(Files.readAllBytes(Paths.get("rsc/les_mis_135-0.txt")), StandardCharsets.UTF_8);
        Pattern pattern = Pattern.compile("[\\p{L}\\p{N}_]+");
        Matcher matcher = pattern.matcher(text.toLowerCase());
        Map<String, Integer> map = new LinkedHashMap<>(); // keeps first-seen order
        while (matcher.find()) {
            map.merge(matcher.group(), 1, Integer::sum);
        }
        /* print out top 10 (the sort is stable, so ties keep first-seen order) */
        List<Map.Entry<String, Integer>> list = new ArrayList<>(map.entrySet());
        list.sort((a, b) -> Integer.compare(b.getValue(), a.getValue()));
        System.out.printf("%10s %6s%n", "WORD", "COUNT");
        for (int i = 0; i < 10; i++) {
            System.out.printf("%10s %6d%n", list.get(i).getKey(), list.get(i).getValue());
        }
    }
}
