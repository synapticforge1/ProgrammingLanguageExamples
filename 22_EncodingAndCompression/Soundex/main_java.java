// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated so that H and W do not separate equal codes (the task's Ashcraft caution). See ATTRIBUTION.md.
public class Main {
    private static String getCode(char c) {
        switch (c) {
            case 'B': case 'F': case 'P': case 'V':
                return "1";
            case 'C': case 'G': case 'J': case 'K':
            case 'Q': case 'S': case 'X': case 'Z':
                return "2";
            case 'D': case 'T':
                return "3";
            case 'L':
                return "4";
            case 'M': case 'N':
                return "5";
            case 'R':
                return "6";
            default:
                return "";
        }
    }

    public static String soundex(String s) {
        String code, previous, soundex;
        code = s.toUpperCase().charAt(0) + "";

        previous = getCode(s.toUpperCase().charAt(0));

        for (int i = 1; i < s.length(); i++) {
            char ch = s.toUpperCase().charAt(i);
            if (ch == 'H' || ch == 'W') continue; // H and W do not separate equal codes
            String current = getCode(ch);
            if (current.length() > 0 && !current.equals(previous)) {
                code = code + current;
            }
            previous = current;
        }
        soundex = (code + "0000").substring(0, 4);
        return soundex;
    }

    public static void main(String[] args) {
        String[][] pairs = {
            {"Ashcraft", "A261"}, {"Ashcroft", "A261"}, {"Gauss", "G200"}, {"Ghosh", "G200"},
            {"Hilbert", "H416"}, {"Heilbronn", "H416"}, {"Lee", "L000"}, {"Lloyd", "L300"},
            {"Moses", "M220"}, {"Pfister", "P236"}, {"Robert", "R163"}, {"Rupert", "R163"},
            {"Rubin", "R150"}, {"Tymczak", "T522"}, {"Soundex", "S532"}, {"Example", "E251"}
        };
        for (String[] p : pairs) {
            System.out.println(String.format("%-9s", p[0]) + " -> " + p[1] + " -> " + soundex(p[0]).equals(p[1]));
        }
    }
}
