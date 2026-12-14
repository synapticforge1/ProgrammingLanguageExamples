// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {

    final static String PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\u000b\f";

    static String key = minstdShuffle(PRINTABLE);

    // shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
    static String minstdShuffle(String s) {
        char[] chars = s.toCharArray();
        long state = 1;
        for (int i = chars.length - 1; i > 0; i--) {
            state = state * 48271 % 2147483647;
            int j = (int) (state % (i + 1));
            char t = chars[i];
            chars[i] = chars[j];
            chars[j] = t;
        }
        return new String(chars);
    }

    public static void main(String[] args) {
        String original = "A simple example.";
        String enc = encode(original);
        System.out.print("The original is: " + original + "\n");
        System.out.print("Encoding it with the key: " + key + "\n");
        System.out.print("Gives: " + enc + "\n");
        System.out.print("Decoding it by the same key gives: " + decode(enc) + "\n");
    }

    static String encode(String s) {
        StringBuilder sb = new StringBuilder(s.length());

        for (char c : s.toCharArray())
            sb.append(key.charAt(PRINTABLE.indexOf(c)));

        return sb.toString();
    }

    static String decode(String s) {
        StringBuilder sb = new StringBuilder(s.length());

        for (char c : s.toCharArray())
            sb.append(PRINTABLE.charAt(key.indexOf(c)));

        return sb.toString();
    }
}
