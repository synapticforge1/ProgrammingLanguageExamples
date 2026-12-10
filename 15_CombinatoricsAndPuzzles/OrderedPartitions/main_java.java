// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

public final class Main {

	public static void main(String[] aArgs) {
		System.out.println("Tests of the partitions function:");
		partitions(List.of( 2, 0, 2 ));
		partitions(List.of( 1, 1, 1 ));
	}

	private static void partitions(List<Integer> sizes) {
		System.out.println("\npartitions(" + sizes + ") -> \n");
		final int total = sizes.stream().reduce(0, Integer::sum);
		List<Integer> permutation = IntStream.rangeClosed(1, total).boxed().collect(Collectors.toList());

		do {
	        List<List<Integer>> partition = new ArrayList<List<Integer>>();
	        int sum = 0;
	        boolean isValid = true; 
	        for ( int size : sizes ) {
            	List<Integer> subList = permutation.subList(sum, sum + size);
                if ( ! isIncreasing(subList) ) {
                    isValid = false;
                    break;
                }
                partition.add(subList);
	            sum += size;
	        }
	        
	        if ( isValid ) {
	        	System.out.println(" ".repeat(4) + partition); 
	        }	        
	    } while ( hasNextPermutation(permutation) );
	}
	
	private static boolean hasNextPermutation(List<Integer> aPerm) {
	    final int lastIndex = aPerm.size() - 1;
	    int i = lastIndex;
	    while ( i > 0 && aPerm.get(i - 1) >= aPerm.get(i) ) {
	        i--;
	    }
	    
	    if ( i <= 0 ) {
	        return false;
	    }
	    
	    int j = lastIndex;
	    while ( aPerm.get(j) <= aPerm.get(i - 1) ) {
	        j--;
	    }	    
	    swap(aPerm, i - 1, j);
	    
	    j = lastIndex;
	    while ( i < j ) {
	    	swap(aPerm, i++, j--);
	    }
	    
	    return true;
	}
	
	private static boolean isIncreasing(List<Integer> aList) {
	    return aList.stream().sorted().toList().equals(aList);
	} 
	
	private static void swap(List<Integer> aList, int aOne, int aTwo) {
		final int temp = aList.get(aOne);
	    aList.set(aOne, aList.get(aTwo));
	    aList.set(aTwo, temp);
	}

}
