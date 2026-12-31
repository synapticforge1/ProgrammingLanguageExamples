// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out. The end time b is included.
import java.util.Locale;

public class Main {
  private static void euler (Callable f, double y0, int a, int b, int h) {
    int t = a;
    double y = y0;
    while (t <= b) {
      System.out.printf (Locale.ROOT, "%6.3f %6.3f%n", (double) t, y);
      t += h;
      y += h * f.compute (t, y);
    }
  }

  public static void main (String[] args) {
    Callable cooling = new Cooling ();
    euler (cooling, 100.0, 0, 100, 10);
  }
}

// interface used so we can plug in alternative functions to Euler
interface Callable {
  public double compute (int time, double t);
}

// class to implement the newton cooling equation
class Cooling implements Callable {
  public double compute (int time, double t) {
    return -0.07 * (t - 20);
  }
}
