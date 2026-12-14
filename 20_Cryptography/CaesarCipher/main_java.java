// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args) {
        // The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
        System.out.println( Main.encode( "HI", 2 ));
        System.out.println( Main.encode( "HI", 20 ));

        String str = "The quick brown fox jumped over the lazy dogs";

        System.out.println( str );
        System.out.println( Main.encode( str, 11 ));
        System.out.println( Main.decode( Main.encode( str, 11), 11 ));
    }

    public static String decode(String enc, int offset) {
        return encode(enc, 26-offset);
    }

    public static String encode(String enc, int offset) {
        offset = offset % 26 + 26;
        StringBuilder encoded = new StringBuilder();
        for (char i : enc.toCharArray()) {
            if (Character.isLetter(i)) {
                if (Character.isUpperCase(i)) {
                    encoded.append((char) ('A' + (i - 'A' + offset) % 26 ));
                } else {
                    encoded.append((char) ('a' + (i - 'a' + offset) % 26 ));
                }
            } else {
                encoded.append(i);
            }
        }
        return encoded.toString();
    }
}
