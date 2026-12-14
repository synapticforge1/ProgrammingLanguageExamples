// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.PrintStream;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;

public class Main {
    public static void main(String[] args) {
        PrintStream out = new PrintStream(System.out, true, StandardCharsets.UTF_8);
        for (String s : new String[] {"http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35"}) {
            out.println(URLDecoder.decode(s, StandardCharsets.UTF_8));
        }
    }
}
