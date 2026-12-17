// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added. See ATTRIBUTION.md.
public class Main {
    public static void printAll(Object... things){
        // "things" is an Object[]
        for(Object i:things){
            System.out.println(i);
        }
    }

    public static void main(String[] a) {
        printAll("Mary", "had", "a", "little", "lamb");
        Object[] args = {"Rosetta", "Code", "Is", "Awesome!"};
        printAll(args);
    }
}
