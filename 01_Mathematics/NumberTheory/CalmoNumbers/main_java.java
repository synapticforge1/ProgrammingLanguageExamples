// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (the table of divisors and partial sums). See ATTRIBUTION.md.
import java.io.PrintStream;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;

public final class Main {

	public static void main(String[] args) throws Exception {
		PrintStream out = new PrintStream(System.out, false, "UTF-8");
		out.print("Calmo numbers under 1,000:\n");
		out.print("Number  Eligible divisors           Partial sums\n");
		out.print("------------------------------------------------\n");
		for ( int n = 2; n < 1_000; n++ ) {
			List<Integer> properDivisors = properDivisors(n);
			List<Integer> sums = calmoPartialSums(properDivisors);
			if ( ! sums.isEmpty() ) {
				out.print(String.format("%3d     [%s]  \t[%s]\n", n, join(properDivisors), join(sums)));
			}
		}
		out.flush();
	}

	// The partial sums when the divisors belong to a Calmo number, otherwise an empty list.
	private static List<Integer> calmoPartialSums(List<Integer> properDivisors) {
	    List<Integer> sums = new ArrayList<Integer>();
	    if ( properDivisors.isEmpty() || properDivisors.size() % 3 != 0 ) {
	    	return new ArrayList<Integer>();
	    }

	    for ( int i = 0; i < properDivisors.size(); i += 3 ) {
	    	int sum = properDivisors.get(i) + properDivisors.get(i + 1) + properDivisors.get(i + 2);
	    	if ( ! isPrime(sum) ) {
	    		return new ArrayList<Integer>();
	    	}
	    	sums.add(sum);
	    }
	    return sums;
	}

	private static String join(List<Integer> values) {
		StringBuilder text = new StringBuilder();
		for ( int i = 0; i < values.size(); i++ ) {
			if ( i > 0 ) {
				text.append(", ");
			}
			text.append(values.get(i));
		}
		return text.toString();
	}

	private static List<Integer> properDivisors(int number) {
		Set<Integer> properDivisors = new TreeSet<Integer>();

	    int divisor = 2;
	    while ( divisor * divisor <= number ) {
	        if ( number % divisor == 0 ) {
	        	properDivisors.add(divisor);
	        	properDivisors.add(number / divisor);
	        }
	        divisor += 1;
	    }
	    return new ArrayList<Integer>(properDivisors);
	}

	private static boolean isPrime(int number) {
	    if ( number % 2 == 0 ) {
	    	return number == 2;
	    }

	    int k = 3;
	    while ( k * k <= number ) {
	    	if ( number % k == 0 ) {
	    		return false;
	    	}
	    	k += 2;
	    }
	    return true;
	}

}
