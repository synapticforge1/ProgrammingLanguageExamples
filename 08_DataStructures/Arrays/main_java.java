// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Integer> values = new ArrayList<>();
        values.add(1);
        values.add(3);
        values.set(0, 2);
        System.out.println(values.get(0));
    }
}
