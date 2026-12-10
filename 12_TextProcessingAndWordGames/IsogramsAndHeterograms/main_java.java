// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.file.Path;
import java.util.AbstractSet;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Map;
import java.util.Scanner;
import java.util.TreeSet;
import java.util.stream.Collectors;

public final class Main {

	public static void main(String[] aArgs) throws IOException {
		AbstractSet<IsogramPair> isograms = new TreeSet<IsogramPair>(comparatorIsogram);	
	
		Scanner scanner = new Scanner(Path.of("rsc/unixdict.txt"));
	    while ( scanner.hasNext() ) {
	    	String word = scanner.next().toLowerCase();
	    	final int value = isogramValue(word);
	    	if ( value > 1 || ( word.length() > 10 && value == 1 ) ) {
	    		isograms.add( new IsogramPair(word, value) );
	    	}  	
	    }
	    scanner.close();
	    
	    // One line per n, from the largest n down (the set is already sorted by n, length, word)
	    for ( int n = 9; n > 1; n-- ) {
	    	final int level = n;
	    	var list = isograms.stream().filter( pair -> pair.aValue == level ).map( pair -> pair.aWord ).collect(Collectors.toList());
	    	if ( ! list.isEmpty() ) {
	    		System.out.println("(" + list.size() + ") " + n + "-isograms: " + pyList(list));
	    	}
	    }
	    var heterograms = isograms.stream().filter( pair -> pair.aValue == 1 ).map( pair -> pair.aWord ).collect(Collectors.toList());
	    System.out.println("\n(" + heterograms.size() + ") heterograms with more than 10 chars:");
	    System.out.println(pyList(heterograms));
	} 
	
	private static String pyList(java.util.List<String> aList) {
		return aList.stream().map( w -> "'" + w + "'" ).collect(Collectors.joining(", ", "[", "]"));
	}
	
	private static int isogramValue(String aWord) {
	    Map<Character, Integer> charCounts = new HashMap<Character, Integer>(); 
	    for ( char ch : aWord.toCharArray() ) {
	    	charCounts.merge(ch, 1, Integer::sum);
	    }
	    
	    final int count = charCounts.get(aWord.charAt(0));
	    final boolean identical = charCounts.values().stream().allMatch( i -> i == count );
	    return identical ? count : 0;
	}
	
	private static Comparator<IsogramPair> comparatorIsogram =
		Comparator.comparing(IsogramPair::aValue, Comparator.reverseOrder())
		.thenComparing(IsogramPair::getWordLength, Comparator.reverseOrder())
		.thenComparing(IsogramPair::aWord, Comparator.naturalOrder());
	
	private record IsogramPair(String aWord, int aValue) {
		
		private int getWordLength() {
			return aWord.length();
		}
		
	};

}
