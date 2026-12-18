// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;

public class Main {

	// Park-Miller "minstd" generator, the same in every language: state starts at 1.
	static long state = 1;

	static int randrange(int n) {
		state = state * 48271 % 2147483647;
		return (int) (state % n);
	}

	public static int oneOfN(int n) {
		int choice = 0;

		for(int i = 1; i < n; i++) {
			if(randrange(i+1) == 0)
				choice = i;
		}

		return choice;
	}

	public static void main(String[] args) {
		int n = 10;
		int trials = 1000000;
		int[] bins = new int[n];

		for(int i = 0; i < trials; i++)
			bins[oneOfN(n)]++;

		System.out.println(Arrays.toString(bins));
	}
}
