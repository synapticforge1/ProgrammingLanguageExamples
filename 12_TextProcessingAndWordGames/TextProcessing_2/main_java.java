// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.*;
import java.util.regex.*;
import java.io.*;

public class Main {
    public static final Pattern e = Pattern.compile("\\s+");

    public static void main(String[] args) {
        try {
            BufferedReader infile = new BufferedReader(new FileReader("rsc/readings.txt"));
            Map<String, Integer> dates = new LinkedHashMap<String, Integer>();
            String eingabe;
            int count = 0, invalid = 0, allGood = 0;
            while ((eingabe = infile.readLine()) != null) {
                count++;
                String[] fields = e.split(eingabe.trim());
                if (fields.length == 49) {
                    dates.merge(fields[0], 1, Integer::sum);
                    int good = 0;
                    for (int i = 2; i < fields.length; i += 2) {
                        if (Integer.parseInt(fields[i]) >= 1) good++;
                    }
                    if (good == 24) allGood++;
                } else {
                    invalid++;
                }
            }
            infile.close();
            System.out.println("File = rsc/readings.txt");
            System.out.println("\nDuplicated dates:");
            for (Map.Entry<String, Integer> d : dates.entrySet()) {
                if (d.getValue() > 1) System.out.println("  " + d.getKey() + " (" + d.getValue() + " times)");
            }
            System.out.println("\nTotal number of records   : " + count);
            System.out.println(String.format("Number of invalid records : %d (%.2f%%)", invalid, invalid * 100.0 / count));
            System.out.println(String.format("Number which are all good : %d (%.2f%%)", allGood, allGood * 100.0 / count));
        } catch (IOException ex) {
            System.err.println("Can't open file rsc/readings.txt");
            System.exit(1);
        }
    }
}
