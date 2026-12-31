// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints what main_py.py prints: each step of the scan that hits a root or passes one. The interpolation between two steps is left out.
import java.util.Locale;

public class Main {
    public interface Function {
	public double f(double x);
    }

    private static int sign(double x) {
	return (x < 0.0) ? -1 : (x > 0.0) ? 1 : 0;
    }

    public static void printRoots(Function f, double lowerBound,
				  double upperBound, double step) {
	double x = lowerBound;
	double y = f.f(x);
	int s = sign(y), os = s;

	for (; x <= upperBound ; x += step) {
	    s = sign(y = f.f(x));
	    if (s == 0) {
		System.out.printf(Locale.ROOT, "Root found at %e\n", x);
	    } else if ((s > 0) != (os > 0)) { // as main_py.py: the step after an exact root is not reported again
		System.out.printf(Locale.ROOT, "Root found near %e\n", x);
	    }
	    os = s;
	}
    }

    public static void main(String[] args) {
	Function poly = new Function () {
	    public double f(double x) {
		return x*x*x - 3*x*x + 2*x;
	    }
	};
	printRoots(poly, -1.0, 3, 0.001);
    }
}
