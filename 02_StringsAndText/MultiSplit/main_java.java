// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.*;

public class Main {

    public static void main(String[] args) {
        System.out.println(multiSplit("a!===b=!=c", new String[]{"==", "!=", "="}));
        System.out.println(multiSplit("a!===b=!=c", new String[]{"!=", "==", "="}));
    }

    static List<String> multiSplit(String txt, String[] separators) {
        List<String> result = new ArrayList<>();
        int txtLen = txt.length(), from = 0;

        for (int to = 0; to < txtLen; to++) {
            for (int j = 0; j < separators.length; j++) {
                String sep = separators[j];
                int sepLen = sep.length();
                if (txt.regionMatches(to, sep, 0, sepLen)) {
                    if (to > from)
                        result.add("'" + txt.substring(from, to) + "'");
                    result.add("(" + j + ", " + to + ")");
                    from = to + sepLen;
                    to = from - 1; // compensate for the increment
                    break;
                }
            }
        }
        if (from < txtLen)
            result.add("'" + txt.substring(from) + "'");
        return result;
    }
}
