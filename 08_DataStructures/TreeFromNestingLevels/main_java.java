// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public final class Main {

	public static void main(String[] args) {
		List<List<Integer>> lists = List.of(
 			Arrays.asList(),
			Arrays.asList( 1, 2, 4 ),
			Arrays.asList( 3, 1, 3, 1 ),
			Arrays.asList( 1, 2, 3, 1 ),
			Arrays.asList( 3, 2, 1, 3 ),
			Arrays.asList( 3, 3, 3, 1, 1, 3, 3, 3 )
		);
		
		for ( List<Integer> list : lists ) {
		    List<Object> tree = createTree(list);
		    System.out.println(list + " NESTS TO: " + tree);
		    StringBuilder sb = new StringBuilder();
		    format(tree, 0, 0, sb);
		    System.out.println(" OR " + sb.toString().replace("\n", "\n    ") + "\n");
		}	    
	}
	
	private static List<Object> createTree(List<Integer> list) {
		return makeTree(list, 0, 1);
	}	
	
	private static List<Object> makeTree(List<Integer> list, int index, int depth) {
		List<Object> tree = new ArrayList<Object>();
		int current;
		
		while ( index < list.size() && depth <= ( current = list.get(index) ) ) {
			if ( depth == current ) {
				tree.add(current);
				index += 1;
			} else {
				tree.add(makeTree(list, index, depth + 1));
				final int position = list.subList(index, list.size()).indexOf(depth);
				index += ( position == -1 ) ? list.size() : position;
			}			
		}
		
		return tree;		
	}

	// pprint's _format with width 9 (List.toString gives the one-line text, as Python prints it).
	private static void format(Object v, int indent, int allow, StringBuilder sb) {
		String r = v.toString();
		if ( !( v instanceof List<?> list ) || list.isEmpty() || r.length() <= 9 - indent - allow ) {
			sb.append(r);
			return;
		}
		sb.append("[");
		for ( int i = 0; i < list.size(); i++ ) {
			if ( i > 0 ) {
				sb.append(",\n").append(" ".repeat(indent + 1));
			}
			format(list.get(i), indent + 1, i == list.size() - 1 ? allow + 1 : 1, sb);
		}
		sb.append("]");
	}
	
}
