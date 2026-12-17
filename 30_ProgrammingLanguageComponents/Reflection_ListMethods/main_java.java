// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the listings are sorted and the public methods inherited from java.lang.Object are left out (JDK-version noise).
import java.lang.reflect.Method;
import java.util.Arrays;
import java.util.Comparator;

public class Main {
    public int examplePublicInstanceMethod(char c, double d) {
        return 42;
    }

    private boolean examplePrivateInstanceMethod(String s) {
        return true;
    }

    public static void main(String[] args) {
        Class clazz = Main.class;

        System.out.println("All public methods (including inherited, except java.lang.Object's):");
        Method[] pub = clazz.getMethods();
        Arrays.sort(pub, Comparator.comparing(Method::toString));
        for (Method m : pub) {
            if (m.getDeclaringClass() != Object.class) System.out.println(m);
        }
        System.out.println();
        System.out.println("All declared methods (excluding inherited):");
        Method[] decl = clazz.getDeclaredMethods();
        Arrays.sort(decl, Comparator.comparing(Method::toString));
        for (Method m : decl) {
            System.out.println(m);
        }
    }
}
