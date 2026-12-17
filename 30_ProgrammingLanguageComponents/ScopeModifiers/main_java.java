// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Based on the Rosetta Code Java solution (GFDL 1.3), with the Python task's four x lookups added; Java lambdas cannot redeclare a local, so scoped_local is an anonymous class. See ATTRIBUTION.md.
import java.util.function.Supplier;

public class Main {
    //public: any class may access this member directly
    //protected: this class, subclasses and classes in the same package
    //private: only this class
    //static: one member for the entire JVM
    //no modifier: classes in the same package
    private static int counter;
    protected static int bump() { return ++counter; }

    static String x = "From global scope";

    public void function(int x) {
        //can use x here
        int y;
        //can use x and y here
        {
            int z;
            //can use x, y, and z here
        }
        //can use x and y here, but NOT z
    }

    static void outerfunc() {
        String x = "From scope at outerfunc";

        Supplier<String> scopedLocal = new Supplier<String>() {
            public String get() {
                String x = "scope local";
                return "scoped_local scope gives x = " + x;
            }
        };
        System.out.println(scopedLocal.get());

        Supplier<String> scopedNonlocal = () -> "scoped_nonlocal scope gives x = " + x;
        System.out.println(scopedNonlocal.get());

        Supplier<String> scopedGlobal = () -> "scoped_global scope gives x = " + Main.x;   // Main.x names the static field
        System.out.println(scopedGlobal.get());

        Supplier<String> scopedNotdefinedlocally = () -> "scoped_notdefinedlocally scope gives x = " + x;
        System.out.println(scopedNotdefinedlocally.get());
    }

    public static void main(String[] args) {
        bump();
        outerfunc();
    }
}
