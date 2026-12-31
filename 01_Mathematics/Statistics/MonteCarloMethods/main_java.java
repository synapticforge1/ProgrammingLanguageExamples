// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
import java.util.Locale;

public class Main {
	static final long M = 2147483647L;
	static long state = 1;

	static long coordinate(){
		state = state * 48271 % M;
		return 2 * state - M;//range -1 to 1, in units of 1/M
	}

	public static void main(String[] args) {
		// Note (Java and Kotlin): printf follows the system's language (3,14 on a German system); Locale.ROOT gives a point.
		System.out.printf(Locale.ROOT, "%.7f%n", getPi(1000));
		System.out.printf(Locale.ROOT, "%.7f%n", getPi(1000000));
		System.out.printf(Locale.ROOT, "%.7f%n", getPi(10000000));
	}
	public static double getPi(int numThrows){
		int inCircle= 0;
		for(int i= 0;i < numThrows;i++){
			//a square with a side of length 2 centered at 0 has 
			//x and y range of -1 to 1
			long randX= coordinate();
			long randY= coordinate();
			//square of the distance from (0,0) = (x-0)^2+(y-0)^2
			long dist2= randX * randX + randY * randY;
			if(dist2 < M * M){//circle with diameter of 2 has radius of 1
				inCircle++;
			}
		}
		return 4.0 * inCircle / numThrows;
	}
}
