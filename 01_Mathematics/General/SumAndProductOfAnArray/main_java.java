// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
import java.util.Arrays;

public class Main
{
 public static void main(final String[] args)
 {
  int[] arg = {1,2,3,4};
  System.out.printf("%d\n", Arrays.stream(arg).sum());
  System.out.printf("%d\n", Arrays.stream(arg).reduce(1, (a, b) -> a * b));
 }
}
