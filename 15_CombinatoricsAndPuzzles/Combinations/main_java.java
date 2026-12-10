// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added and output in the shared format. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.List;

public final class Main {

	public static void main(String[] args) {
		for (List<Integer> c : createCombinations(List.of( 0, 1, 2, 3, 4 ), 3)) {
			StringBuilder sb = new StringBuilder();
			for (int x : c) {
				if (sb.length() > 0) sb.append(' ');
				sb.append(x);
			}
			System.out.println(sb);
		}
	}
	
	private static <T> List<List<T>> createCombinations(List<T> elements, int k) {
		List<List<T>> combinations = new ArrayList<List<T>>();
		createCombinations(elements, k, new ArrayList<T>(), combinations, 0);
		return combinations;
	}
	
	private static <T> void createCombinations(
			List<T> elements, int k, List<T> accumulator, List<List<T>> combinations, int index) {
		if ( accumulator.size() == k ) {
		    combinations.addFirst( new ArrayList<T>(accumulator) );
		} else if ( k - accumulator.size() <= elements.size() - index ) {
		    createCombinations(elements, k, accumulator, combinations, index + 1);
		    accumulator.add(elements.get(index));
		    createCombinations(elements, k, accumulator, combinations, index + 1);
		    accumulator.removeLast();
		}
	}

}
