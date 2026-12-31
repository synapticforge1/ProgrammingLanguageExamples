// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added and the output made shared. See ATTRIBUTION.md.
public class Main {
    public static boolean except(double numer, double denom){
        try{
            int dummy = (int)numer / (int)denom;//ArithmeticException is only thrown from integer math
            return false;
        }catch(ArithmeticException e){return true;}
    }

    public static void main(String[] args) {
        double[][] cases = {{0, 40}, {40, 0}};
        for (double[] c : cases) {
            if (except(c[0], c[1])) {
                System.out.println("Attempt to divide by zero");
            } else {
                System.out.println(c[0] / c[1]);
            }
        }
    }
}
