// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Based on the Rosetta Code Java solution (GFDL 1.3) (a reference set to null is undefined), adapted to the shared test data. See ATTRIBUTION.md.
// Java forbids reading an unassigned local (compile error) and forbids "int i = null"; an object reference may be null.
public class Main {
    static Object name = null;

    static void check(String which) {
        if (name == null)
            System.out.println("name is undefined at " + which + " check");
    }

    public static void main(String[] args) {
        check("first");
        name = "Chocolate";
        check("second");
        name = null;
        check("third");
        name = Integer.valueOf(42);
        check("fourth");
        System.out.println("Done");
    }
}
