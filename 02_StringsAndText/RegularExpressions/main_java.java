// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Main {
    public static void main(String[] args) {
        String str = "This is a string";

        /* matches() tests the entire string, so allow anything before "string" */
        if (str.matches(".*string")) {
            System.out.println("Ends with string.");
        }

        /* substitute part of the string using a pattern */
        Matcher m = Pattern.compile(" a ").matcher(str);
        System.out.println(m.replaceAll(" another "));
    }
}
