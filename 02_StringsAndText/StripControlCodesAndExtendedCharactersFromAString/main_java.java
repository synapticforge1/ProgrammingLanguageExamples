// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class named Main and the shared test data (one string, both results). See ATTRIBUTION.md.
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.util.function.IntPredicate;

public class Main {

    public static void main(String[] args) {
        String s = "\b" + "a\0b\n\rc\fdÃ";
        PrintStream out = new PrintStream(System.out, true, StandardCharsets.UTF_8);
        out.println(stripChars(s, c -> c > '\u001F' && c != '\u007F'));
        out.println(stripChars(s, c -> c > '\u001F' && c < '\u007F'));
    }

    static String stripChars(String s, IntPredicate include) {
        return s.codePoints().filter(include::test).collect(StringBuilder::new,
                StringBuilder::appendCodePoint, StringBuilder::append).toString();
    }
}
