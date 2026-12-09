// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

public class Main {
	public static boolean ordered(double[] first, double[] second){
		if(first.length == 0) return true;
		if(second.length == 0) return false;
		if(first[0] == second[0])
			return ordered(Arrays.copyOfRange(first, 1, first.length),
					Arrays.copyOfRange(second, 1, second.length));
		return first[0] < second[0];
	}

	public static <T extends Comparable<? super T>> boolean ordered(List<T> first, List<T> second){
		int i = 0;
		for(; i < first.size() && i < second.size();i++){
			int cmp = first.get(i).compareTo(second.get(i));
			if(cmp == 0) continue;
			if(cmp < 0) return true;
			return false;
		}
		return i == first.size();
	}

	public static boolean ordered2(double[] first, double[] second){
		int i = 0;
		for(; i < first.length && i < second.length;i++){
			if(first[i] == second[i]) continue;
			if(first[i] < second[i]) return true;
			return false;
		}
		return i == first.length;
	}

	public static void main(String[] args) {
		List<List<Integer>> lists = List.of(
			List.of(1, 2, 3, 4, 5), List.of(1, 2, 1, 5, 2, 2), List.of(1, 2, 1, 5, 2), List.of(1, 2, 1, 5, 2),
			List.of(1, 2, 1, 3, 2), List.of(1, 2, 0, 4, 4, 0, 0, 0), List.of(1, 2, 0, 4, 4, 1, 0, 0));
		for (int i = 0; i < lists.size(); i++) {
			String s = lists.get(i).stream().map(String::valueOf).collect(Collectors.joining(", "));
			System.out.println("list" + (i + 1) + " : [" + s + "]");
		}
		System.out.println();
		for (int i = 0; i + 1 < lists.size(); i++) {
			// a > b  <=>  b is ordered strictly before a (equal lists are "ordered" both ways, so rule that out)
			boolean gt = ordered(lists.get(i + 1), lists.get(i)) && !lists.get(i + 1).equals(lists.get(i));
			System.out.println("list" + (i + 1) + " > list" + (i + 2) + " = " + (gt ? "True" : "False"));
		}
	}
}
