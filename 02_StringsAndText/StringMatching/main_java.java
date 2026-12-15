// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.StringJoiner;

public class Main {
    public static void main(String[] args) {
        String string = "abracadabra";
        String suffix = "abra";
        System.out.println(string + " begins with " + suffix + ": " + tf(string.startsWith(suffix)));
        System.out.println(string + " ends with " + suffix + ": " + tf(string.endsWith(suffix)));
        if (string.contains(suffix)) {
            StringJoiner indices = new StringJoiner(", ");
            int indexOf;
            int offset = 0;
            while ((indexOf = string.indexOf(suffix, offset)) != -1) {
                indices.add(String.valueOf(indexOf));
                offset = indexOf + 1;
            }
            System.out.println(string + " contains " + suffix + " at these indices: " + indices);
        } else {
            System.out.println(string + " does not contain " + suffix + ".");
        }
    }

    static String tf(boolean b) {
        return b ? "True" : "False";
    }
}
