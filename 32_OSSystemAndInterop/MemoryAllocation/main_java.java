// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added. See ATTRIBUTION.md.
// Garbage collected: allocation is new/array creation, and releasing is dropping the last reference (the collector reclaims it later).
import java.util.Arrays;

public class Main {
    public static void main(String[] args) {
        // Allocated objects are deallocated automatically once there are no more references to them
        int[] ints = new int[10];
        for (int i = 0; i < 10; i++) ints[i] = i * i;
        System.out.println("heap: 10 ints filled with i*i, sum = " + Arrays.stream(ints).sum());

        ints = Arrays.copyOf(ints, 11); // a new, larger array; the old one becomes garbage
        ints[10] = 100;
        System.out.println("heap: grown to " + ints.length + " ints, last = " + ints[10] + ", sum = " + Arrays.stream(ints).sum());

        int[] zeroed = new int[10]; // zero-filled by the JVM
        System.out.println("heap: zeroed 10 ints, sum = " + Arrays.stream(zeroed).sum());

        int sum = 0; // primitives and locals live in the stack frame
        for (int i = 0; i < 10; i++) sum += i * 3;
        System.out.println("stack: 10 ints filled with i*3, sum = " + sum);

        ints = null;
        zeroed = null; // drop the references
        System.out.println("released");
    }
}
