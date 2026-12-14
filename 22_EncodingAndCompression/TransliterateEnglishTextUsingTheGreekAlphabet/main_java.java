// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.PrintStream;
import java.util.List;

public final class Main {

    public static void main(String[] args) throws Exception {
        PrintStream out = new PrintStream(System.out, true, "UTF-8");
        List<String> tests = List.of(
            """
            I was looking at some rhododendrons in my back garden,
            dressed in my khaki shorts, when the telephone rang.
            As I answered it, I cheerfully glimpsed that the July sun
            caused a fragment of black pine wax to ooze on the velvet quilt
            laying in my patio.""");

        String[][] pairs = new String[][] {
            { "CH", "Χ" }, { "Ch", "Χ" }, { "ch", "χ" }, { "CK", "Κ" }, { "Ck", "Κ" }, { "ck", "κ" },
            { "EE", "Η" }, { "Ee", "Η" }, { "ee", "η" }, { "KH", "Χ" }, { "Kh", "Χ" }, { "kh", "χ" },
            { "OO", "Ω" }, { "Oo", "Ω" }, { "oo", "ω" }, { "PH", "Φ" }, { "Ph", "Φ" }, { "ph", "φ" },
            { "PS", "Ψ" }, { "Ps", "Ψ" }, { "ps", "ψ" }, { "RH", "Ρ" }, { "Rh", "Ρ" }, { "rh", "ρ" },
            { "TH", "Θ" }, { "Th", "Θ" }, { "th", "θ" }, { "A", "Α" }, { "a", "α" }, { "B", "Β" },
            { "b", "β" }, { "C", "Κ" }, { "c", "κ" }, { "D", "Δ" }, { "d", "δ" }, { "E", "Ε" }, { "e", "ε" },
            { "F", "Φ" }, { "f", "φ" }, { "G", "Γ" }, { "g", "γ" }, { "H", "Η" }, { "h", "η" }, { "I", "Ι" },
            { "i", "ι" }, { "J", "Ι" }, { "j", "ι" }, { "K", "Κ" }, { "k", "κ" }, { "L", "Λ" }, { "l", "λ" },
            { "M", "Μ" }, { "m", "μ" }, { "N", "Ν" }, { "n", "ν" }, { "O", "Ο" }, { "o", "ο" }, { "P", "Π" },
            { "p", "π" }, { "Q", "Κ" }, { "q", "κ" }, { "R", "Ρ" }, { "r", "ρ" }, { "S", "Σ" }, { "s", "σ" },
            { "T", "Τ" }, { "t", "τ" }, { "U", "Υ" }, { "u", "υ" }, { "V", "Β" }, { "v", "β" }, { "W", "Ω" },
            { "w", "ω" }, { "X", "Ξ" }, { "x", "ξ" }, { "Y", "Υ" }, { "y", "υ" }, { "Z", "Ζ" }, { "z", "ζ" } };

        for ( String test : tests ) {
            String greek = test;
            for ( int i = 0; i < greek.length(); i++ ) {
                if ( greek.charAt(i) == 's' && ( i + 1 == greek.length() || ! Character.isAlphabetic(greek.charAt(i + 1)) ) ) {
                    greek = greek.substring(0, i) + 'ς' + greek.substring(i + 1);
                }
            }

            for ( String[] pair : pairs ) {
                greek = greek.replace(pair[0], pair[1]);
            }
            out.println(greek);
        }
    }

}
