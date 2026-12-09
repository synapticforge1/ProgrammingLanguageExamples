// Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
// Adapted from the Rosetta Code Java solution (GFDL 1.3), rewritten as a single-file Main class with a test driver. See ATTRIBUTION.md.
import java.util.List;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Iterator;
import java.util.stream.Collectors;

public class Main {
    public static <E extends Comparable<? super E>> List<E> mergeSort(List<E> m){
        if(m.size() <= 1) return m;

        int middle = m.size() / 2;
        List<E> left = m.subList(0, middle);
        List<E> right = m.subList(middle, m.size());

        right = mergeSort(right);
        left = mergeSort(left);
        List<E> result = merge(left, right);

        return result;
    }

    public static <E extends Comparable<? super E>> List<E> merge(List<E> left, List<E> right){
        List<E> result = new ArrayList<E>();
        Iterator<E> it1 = left.iterator();
        Iterator<E> it2 = right.iterator();

        E x = it1.next();
        E y = it2.next();
        while (true){
            //change the direction of this comparison to change the direction of the sort
            if(x.compareTo(y) <= 0){
                result.add(x);
                if(it1.hasNext()){
                    x = it1.next();
                }else{
                    result.add(y);
                    while(it2.hasNext()){
                        result.add(it2.next());
                    }
                    break;
                }
            }else{
                result.add(y);
                if(it2.hasNext()){
                    y = it2.next();
                }else{
                    result.add(x);
                    while (it1.hasNext()){
                        result.add(it1.next());
                    }
                    break;
                }
            }
        }
        return result;
    }

    static String show(List<Integer> a) {
        return a.stream().map(String::valueOf).collect(Collectors.joining(" "));
    }

    public static void main(String[] args) {
        List<Integer> a = Arrays.asList(4, 65, 2, -31, 0, 99, 2, 83, 782, 1);
        System.out.println(show(a));
        System.out.println(show(mergeSort(a)));
    }
}
