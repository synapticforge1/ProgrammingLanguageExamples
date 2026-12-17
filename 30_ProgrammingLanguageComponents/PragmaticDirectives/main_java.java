// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Based on the Rosetta Code Java solution (GFDL 1.3), with a main added that shows each annotation. See ATTRIBUTION.md.
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public final class Main {

	public static void main(String[] aArgs) throws Exception {
		Main m = new Main();
		m.Display();
		m.uncheckedWarning();
		System.out.println(list("a", "b", "c"));
		for (String name : new String[] { "Display" }) {
			Method method = Main.class.getMethod(name);
			System.out.println(name + " @Deprecated at run time: " + method.isAnnotationPresent(Deprecated.class));
		}
		System.out.println("Adder @FunctionalInterface at run time: " + Adder.class.isAnnotationPresent(FunctionalInterface.class));
		Adder adder = (a, b) -> a + b;
		System.out.println("adder.add(2, 3) = " + adder.add(2, 3));
	}

	@FunctionalInterface
	public interface Adder {   			 // This annotation indicates a functional interface,
	    abstract int add(int a, int b);  // which has exactly one abstract method.
	}

	@Deprecated
    public void Display() {
        System.out.println("This author is indicating that this method is deprecated");
    }

	@SuppressWarnings({"unchecked", "rawtypes"})
	public void uncheckedWarning() {
	    List words = new ArrayList();
	    words.add("hello");
	    System.out.println("THe compiler is warning that the generic type declaration is missing.");
	    System.out.println("The correct syntax is: List<String> words = new ArrayList<String>()");
	}

	@SafeVarargs
	public static <T> List<T> list(final T... items) {
		System.out.println("This annotation suppresses unchecked warnings about a non-reifiable variable arity type");
	    return Arrays.asList(items);
	}

}
