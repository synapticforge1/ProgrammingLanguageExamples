// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    static String swapcase(String s) {
        StringBuilder sb = new StringBuilder();
        for (char c : s.toCharArray())
            sb.append(Character.isUpperCase(c) ? Character.toLowerCase(c) : Character.toUpperCase(c));
        return sb.toString();
    }

    static String capitalize(String s) {
        return s.isEmpty() ? s : s.substring(0, 1).toUpperCase() + s.substring(1).toLowerCase();
    }

    // like Python's str.title(): a letter after a non-letter starts a word
    static String title(String s) {
        StringBuilder sb = new StringBuilder();
        boolean prevAlpha = false;
        for (char c : s.toCharArray()) {
            boolean a = Character.isLetter(c);
            sb.append(a ? (prevAlpha ? Character.toLowerCase(c) : Character.toUpperCase(c)) : c);
            prevAlpha = a;
        }
        return sb.toString();
    }

    // like Python's string.capwords(): capitalize each space-separated word
    static String capwords(String s) {
        String[] words = s.split(" ");
        for (int i = 0; i < words.length; i++) words[i] = capitalize(words[i]);
        return String.join(" ", words);
    }

    public static void main(String[] args) {
        String str = "alphaBETA";
        System.out.println(str.toUpperCase());
        System.out.println(str.toLowerCase());
        System.out.println(swapcase(str));
        System.out.println(capitalize("fOo bAR"));
        System.out.println(title("fOo bAR"));
        System.out.println(capwords("fOo bAR"));
        System.out.println(title("foo's bar"));
        System.out.println(capwords("foo's bar"));
    }
}
