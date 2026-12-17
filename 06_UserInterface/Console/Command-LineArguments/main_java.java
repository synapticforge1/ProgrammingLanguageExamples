// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
  public static void main(String[] args) {
     for(int i = 0; i < args.length; i++)
        System.out.println("argument #" + i + " is " + args[i]);
  }
}
