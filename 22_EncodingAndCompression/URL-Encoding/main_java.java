// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (UTF-8 bytes, upper-case hex, a space is %20). See ATTRIBUTION.md.
import java.nio.charset.StandardCharsets;

public class Main {
    static String encode(String string) {
        StringBuilder encoded = new StringBuilder();
        for (byte b : string.getBytes(StandardCharsets.UTF_8)) {
            char character = (char) (b & 0xFF);
            switch (character) {
                default -> {
                    if (alphanumeric(character))
                        encoded.append(character);
                    else {
                        encoded.append("%");
                        encoded.append("%02X".formatted((int) character));
                    }
                }
            }
        }
        return encoded.toString();
    }

    static boolean alphanumeric(char character) {
        return (character >= 'A' && character <= 'Z')
            || (character >= 'a' && character <= 'z')
            || (character >= '0' && character <= '9');
    }

    public static void main(String[] args) {
        System.out.println(encode("http://foo bar/"));
        System.out.println(encode("Hello, World! ~-._*'()+ é€"));
    }
}
