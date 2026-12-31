// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the class is Main (verify runs the single-file launcher), the edges are sorted first and the walk
// starts with both ends of the first edge, so the perimeter matches main_py.py (RC's walk gave [11, 1, 17, 23] for F); the output follows main_py.py.
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;

public final class Main {

	public static void main(String[] aArgs) {
		final List<Integer> perimeterFormatQ = Arrays.asList( 8, 1, 3 );
		final List<Integer> perimeterFormatR = Arrays.asList( 1, 3, 8 );
		final List<Integer> perimeterFormatU = Arrays.asList( 18, 8, 14, 10, 12, 17, 19 );
		final List<Integer> perimeterFormatV = Arrays.asList( 8, 14, 10, 12, 17, 19, 18 );
		
		final List<Edge> edgeFormatE = Arrays.asList( new Edge(1, 11), new Edge(7, 11), new Edge(1, 7) );	
		final List<Edge> edgeFormatF =
			Arrays.asList( new Edge(11, 23), new Edge(1, 17), new Edge(17, 23), new Edge(1, 11) );
		final List<Edge> edgeFormatG = Arrays.asList( new Edge(8, 14), new Edge(17, 19),
			new Edge(10, 12), new Edge(10, 14), new Edge(12, 17), new Edge(8, 18), new Edge(18, 19) );
		final List<Edge> edgeFormatH = 
			Arrays.asList( new Edge(1, 3), new Edge(9, 11), new Edge(3, 11), new Edge(1, 11) );		
		
		System.out.println("Perimeter format equality checks:");
		System.out.println("  Q " + ( isSameFace(perimeterFormatQ, perimeterFormatR) ? "==" : "!=" ) + " R");
		System.out.println("  U " + ( isSameFace(perimeterFormatU, perimeterFormatV) ? "==" : "!=" ) + " V");

		System.out.println();
		System.out.println("Edge to perimeter format translations:");
		List<List<Edge>> edgeFormatFaces = List.of( edgeFormatE, edgeFormatF, edgeFormatG, edgeFormatH ); 
		String names = "EFGH";
		for ( int k = 0; k < edgeFormatFaces.size(); k++ ) {
			List<Edge> edgeFormatFace = edgeFormatFaces.get(k);
			List<Integer> perimeterFormatFace = toPerimeterFormatFace(edgeFormatFace);
			List<Edge> shown = new ArrayList<Edge>(edgeFormatFace);
			Collections.sort(shown);
			String text = shown.toString();
			System.out.println("  " + names.charAt(k) + ": {" + text.substring(1, text.length() - 1) + "}");
		    if ( perimeterFormatFace.isEmpty() ) {
		    	System.out.println("     -> >>>Error! Invalid edge format<<<");
		    } else {
		        System.out.println("     -> " + perimeterFormatFace);
		    }
		}
	}
	
	private static boolean isSameFace(List<Integer> aOne, List<Integer> aTwo) {
		if ( aOne.size() != aTwo.size() || aOne.isEmpty() ||
			! new HashSet<Integer>(aOne).equals( new HashSet<Integer>(aTwo) )) {
			return false;
		}

		List<Integer> copyTwo = new ArrayList<Integer>(aTwo);
		for ( int i = 0; i < 2; i++ ) {
			int start = copyTwo.indexOf(aOne.get(0));
			List<Integer> test = new ArrayList<Integer>(copyTwo.subList(start, copyTwo.size()));
			test.addAll(copyTwo.subList(0, start));
			if ( aOne.equals(test) ) {
			    return true;
			}
			Collections.reverse(copyTwo);
		}	
		return false;
	}
	
	private static List<Integer> toPerimeterFormatFace(List<Edge> aEdgeFormatFace) {
		if ( aEdgeFormatFace.isEmpty() ) {
			return Collections.emptyList();
		}		
		
		List<Edge> edges = new ArrayList<Edge>(aEdgeFormatFace);
		Collections.sort(edges);
		List<Integer> result = new ArrayList<Integer>();
		Edge firstEdge = edges.remove(0);
		int nextVertex = firstEdge.second;
		result.add(firstEdge.first);
		result.add(nextVertex);
		
		while ( ! edges.isEmpty() ) {
			int index = -1;
			for ( Edge edge : edges ) {
				if ( edge.first == nextVertex || edge.second == nextVertex ) {
			        index = edges.indexOf(edge);
			        nextVertex = ( nextVertex == edge.first ) ? edge.second : edge.first;
			        break;
				}
			}			
			if ( index == -1 ) {
				return Collections.emptyList();
			}
			result.add(nextVertex);
			edges.remove(index);
		}
		
		if ( nextVertex != firstEdge.first ) {
		    return Collections.emptyList();
		}		
		result.remove(result.size() - 1);
		return result;
	}
	
	private static class Edge implements Comparable<Edge> {
		
		public Edge(int aFirst, int aSecond) {
			first = aFirst;
			second = aSecond;
		}
		
		@Override
		public int compareTo(Edge aOther) {
			return first != aOther.first ? Integer.compare(first, aOther.first) : Integer.compare(second, aOther.second);
		}
		
		@Override
		public String toString() {
			return "(" + first + ", " + second + ")";
		}
		
		private int first, second;
		
	}

}
