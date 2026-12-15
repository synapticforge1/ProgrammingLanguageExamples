// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added. See ATTRIBUTION.md.
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;

public class Main {
    public static void main(String[] args) {
        PrintStream out = new PrintStream(System.out, true, StandardCharsets.UTF_8);
        for (String s : new String[] { "Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢" }) {
            int byteLength = s.getBytes(StandardCharsets.UTF_8).length;
            int charLength = s.codePointCount(0, s.length()); // s.length() counts UTF-16 units
            out.println(s + ": " + byteLength + " bytes, " + charLength + " characters");
        }
    }
}
