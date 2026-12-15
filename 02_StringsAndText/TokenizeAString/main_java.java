// Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added. See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args) {
        String toTokenize = "Hello,How,Are,You,Today";
        System.out.println(String.join(".", toTokenize.split(",")));
    }
}
