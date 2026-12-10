// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

public class Main<V> {

	public List<List<V>> product(List<List<V>> lists) {
		List<List<V>> product = new ArrayList<>();

		// We first create a list for each value of the first list
		product(product, new ArrayList<>(), lists);

		return product;
	}

	private void product(List<List<V>> result, List<V> existingTupleToComplete, List<List<V>> valuesToUse) {
		for (V value : valuesToUse.get(0)) {
			List<V> newExisting = new ArrayList<>(existingTupleToComplete);
			newExisting.add(value);

			// If only one column is left
			if (valuesToUse.size() == 1) {
				// We create a new list with the exiting tuple for each value with the value
				// added
				result.add(newExisting);
			} else {
				// If there are still several columns, we go into recursion for each value
				List<List<V>> newValues = new ArrayList<>();
				// We build the next level of values
				for (int i = 1; i < valuesToUse.size(); i++) {
					newValues.add(valuesToUse.get(i));
				}

				product(result, newExisting, newValues);
			}
		}
	}

	@SafeVarargs
	static List<List<Integer>> lists(List<Integer>... ls) {
		return new ArrayList<>(Arrays.asList(ls));
	}

	static List<Integer> l(Integer... v) {
		return new ArrayList<>(Arrays.asList(v));
	}

	public static void main(String[] args) {
		List<List<List<Integer>>> cases = List.of(
			lists(l(1, 2), l(3, 4)),
			lists(l(3, 4), l(1, 2)),
			lists(l(1, 2), l()),
			lists(l(), l(1, 2)),
			lists(l(1776, 1789), l(7, 12), l(4, 14, 23), l(0, 1)),
			lists(l(1, 2, 3), l(30), l(500, 100)),
			lists(l(1, 2, 3), l(), l(500, 100)));

		Main<Integer> cartesianProduct = new Main<>();
		for (List<List<Integer>> input : cases) {
			String left = input.stream().map(List::toString).collect(Collectors.joining(" x "));
			System.out.println(left);
			System.out.println(cartesianProduct.product(input));
			System.out.println();
		}
	}
}
