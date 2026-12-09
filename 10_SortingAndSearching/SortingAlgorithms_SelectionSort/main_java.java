// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.stream.Collectors;

public class Main {
    public static void sort(int[] nums){
        for(int currentPlace = 0;currentPlace<nums.length-1;currentPlace++){
            int smallest = Integer.MAX_VALUE;
            int smallestAt = currentPlace+1;
            for(int check = currentPlace; check<nums.length;check++){
                if(nums[check]<smallest){
                    smallestAt = check;
                    smallest = nums[check];
                }
            }
            int temp = nums[currentPlace];
            nums[currentPlace] = nums[smallestAt];
            nums[smallestAt] = temp;
        }
    }

    static String join(int[] a) {
        return Arrays.stream(a).mapToObj(String::valueOf).collect(Collectors.joining(" "));
    }

    public static void main(String[] args) {
        int[] a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
        System.out.println(join(a));
        sort(a);
        System.out.println(join(a));
    }
}
