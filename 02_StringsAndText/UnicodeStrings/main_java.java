// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Transliterated from main_py.py (Rosetta Code has no Java solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args) {
        String u = "abcdé";
        // codePointBefore reads the code point ending at the end (charAt would give a UTF-16 unit)
        System.out.println(u.codePointBefore(u.length()));
    }
}
