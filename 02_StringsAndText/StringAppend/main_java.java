// Rosetta Code: String append - https://rosettacode.org/wiki/String_append
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args) {
        StringBuilder sb = new StringBuilder();
        sb.append("12345678");
        sb.append("9!");
        System.out.println(sb.toString());
    }
}
