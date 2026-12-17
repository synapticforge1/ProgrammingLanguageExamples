// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its generic Pair class (a bespoke object) to return two values.
public class Main {
  public static void main(String[] args) {
    Pair<Integer, Integer> r = addsub(33, 12);
    System.out.println("33 + 12 = " + r.getLeftVal());
    System.out.println("33 - 12 = " + r.getRightVal());
  }

  // Return a bespoke object. Permits any number and type of value to be returned.
  static Pair<Integer, Integer> addsub(int x, int y) {
    return new Pair<Integer, Integer>(x + y, x - y);
  }

  private static class Pair<L, R> {
    private L leftVal;
    private R rightVal;

    public Pair(L nv_, R sv_) {
      leftVal = nv_;
      rightVal = sv_;
    }
    public L getLeftVal() {
      return leftVal;
    }
    public R getRightVal() {
      return rightVal;
    }
  }
}
