// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.*;

public class Main {

    final static String[] input = {"44 Solomon", "42 Jason", "42 Errol",
        "41 Garry", "41 Bernard", "41 Barry", "39 Stephen"};

    // prints one result line in the shared format: "  <rank>, [<score>, '<name>']"
    private static void line(String rank, String entry) {
        String[] p = entry.split("\\s+");
        System.out.printf("  %s, [%s, '%s']%n", rank, p[0], p[1]);
    }

    public static void main(String[] args) {
        int len = input.length;

        System.out.println("\nScores to be ranked (best first):");
        for (String s : input) System.out.println("        " + s);

        Map<String, int[]> map = new TreeMap<>((a, b) -> b.compareTo(a));
        for (int i = 0; i < len; i++) {
            String key = input[i].split("\\s+")[0];
            int[] arr;
            if ((arr = map.get(key)) == null)
                arr = new int[]{i, 0};
            arr[1]++;
            map.put(key, arr);
        }
        int[][] groups = map.values().toArray(new int[map.size()][]);

        standardRanking(len, groups);
        modifiedRanking(len, groups);
        denseRanking(len, groups);
        ordinalRanking(len);
        fractionalRanking(len, groups);
    }

    private static void standardRanking(int len, int[][] groups) {
        System.out.println("\nscRank:");
        for (int i = 0, rank = 0, group = 0; i < len; i++) {
            if (group < groups.length && i == groups[group][0]) {
                rank = i + 1;
                group++;
            }
            line(String.format("%3d", rank), input[i]);
        }
    }

    private static void modifiedRanking(int len, int[][] groups) {
        System.out.println("\nmcRank:");
        for (int i = 0, rank = 0, group = 0; i < len; i++) {
            if (group < groups.length && i == groups[group][0])
                rank += groups[group++][1];
            line(String.format("%3d", rank), input[i]);
        }
    }

    private static void denseRanking(int len, int[][] groups) {
        System.out.println("\ndRank:");
        for (int i = 0, rank = 0; i < len; i++) {
            if (rank < groups.length && i == groups[rank][0])
                rank++;
            line(String.format("%3d", rank), input[i]);
        }
    }

    private static void ordinalRanking(int len) {
        System.out.println("\noRank:");
        for (int i = 0; i < len; i++)
            line(String.format("%3d", i + 1), input[i]);
    }

    private static void fractionalRanking(int len, int[][] groups) {
        System.out.println("\nfRank:");
        float rank = 0;
        for (int i = 0, tmp = 0, group = 0; i < len; i++) {
            if (group < groups.length && i == groups[group][0]) {
                tmp += groups[group++][1];
                rank = (i + 1 + tmp) / 2.0F;
            }
            line(String.format(Locale.ROOT, "%2.1f", rank), input[i]);
        }
    }
}
