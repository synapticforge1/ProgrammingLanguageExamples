// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for the shared test data, a missing java.util.Iterator import and the single-file launcher (class Main). See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.Iterator;
import java.util.LinkedList;

public class Main{
	// note: the input list is destroyed
	public static <E extends Comparable<? super E>> 
	LinkedList<E> strandSort(LinkedList<E> list){
		if(list.size() <= 1) return list;

		LinkedList<E> result = new LinkedList<E>();
		while(list.size() > 0){
			LinkedList<E> sorted = new LinkedList<E>();
			sorted.add(list.removeFirst()); //same as remove() or remove(0)
			for(Iterator<E> it = list.iterator(); it.hasNext(); ){
				E elem = it.next();
				if(sorted.peekLast().compareTo(elem) <= 0){
					sorted.addLast(elem); //same as add(elem) or add(0, elem)
					it.remove();
				}
			}
			result = merge(sorted, result);
		}
		return result;
	}

	private static <E extends Comparable<? super E>>
	LinkedList<E> merge(LinkedList<E> left, LinkedList<E> right){
		LinkedList<E> result = new LinkedList<E>();
		while(!left.isEmpty() && !right.isEmpty()){
			//change the direction of this comparison to change the direction of the sort
			if(left.peek().compareTo(right.peek()) <= 0)
				result.add(left.remove());
			else
				result.add(right.remove());
		}
		result.addAll(left);
		result.addAll(right);
		return result;
	}

	static String join(LinkedList<Integer> l){
		StringBuilder sb = new StringBuilder();
		for(int x : l) sb.append(sb.length() > 0 ? " " : "").append(x);
		return sb.toString();
	}
	
	public static void main(String[] args){
		LinkedList<Integer> list = new LinkedList<Integer>(Arrays.asList(4, 65, 2, -31, 0, 99, 2, 83, 782, 1));
		System.out.println(join(list));
		System.out.println(join(strandSort(list)));
	}
}
