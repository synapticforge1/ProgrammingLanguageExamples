// Rosetta Code: String interpolation (included) - https://rosettacode.org/wiki/String_interpolation_(included)
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args) {
        String adjective = "little";
        String lyric = String.format("Mary had a %s lamb.", adjective);
        System.out.println(lyric);
    }
}
