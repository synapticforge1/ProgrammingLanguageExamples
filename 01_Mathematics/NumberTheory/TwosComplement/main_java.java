// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (the table is replaced by one line per value; the class is named Main for the single-file launcher). See ATTRIBUTION.md.
import java.util.List;

public final class Main {

    public static void main(String[] args) {
        List<Integer> examples = List.of( 0, 1, -1, 42, -42, 2147483647, -2147483648 );

        for ( int example : examples ) {
            System.out.println(String.format("n=%d bits=%s flipped=%s plus_one=%s result=%d",
                example, toBinary(example), toBinary(~example), toBinary(twosComplement(example)), twosComplement(example)));
        }
    }

    private static String toBinary(int number) {
        return String.format("%32s", Integer.toBinaryString(number)).replace(" ", "0");
    }

    private static int twosComplement(int number) {
        return ~number + 1;
    }

}
