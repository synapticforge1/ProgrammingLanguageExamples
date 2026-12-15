// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    public static String ltrim(String s) {
        int i = 0;
        while (i < s.length() && Character.isWhitespace(s.charAt(i))) {
            i++;
        }
        return s.substring(i);
    }

    public static String rtrim(String s) {
        int i = s.length() - 1;
        while (i > 0 && Character.isWhitespace(s.charAt(i))) {
            i--;
        }
        return s.substring(0, i + 1);
    }

    public static String trim(String s) {
        return rtrim(ltrim(s));
    }

    static void show(String s) {
        System.out.printf("'%s'\n", s.replace("\t", "\\t").replace("\r", "\\r").replace("\n", "\\n"));
    }

    public static void main(String[] args) {
        String s = " \t \r \n String with spaces  \t  \r  \n  ";
        show(s);
        show(ltrim(s));
        show(rtrim(s));
        show(trim(s));
    }
}
