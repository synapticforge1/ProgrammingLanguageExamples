// Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;

public class Main {
    public static void main(String[] args)
    {
        int[] nums = {2,4,3,1,2};
        for (int i = 0; i < nums.length; i++) System.out.print(nums[i] + (i == nums.length - 1 ? "\n" : " "));
        Arrays.sort(nums);
        for (int i = 0; i < nums.length; i++) System.out.print(nums[i] + (i == nums.length - 1 ? "\n" : " "));
    }
}
