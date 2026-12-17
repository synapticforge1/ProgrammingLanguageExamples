// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Java solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Java has no method-missing hook: call() looks a method up by name with reflection and answers an unknown one itself.
import java.lang.reflect.Method;

public class Main {
    public static class Example {
        public void foo() { System.out.println("this is foo"); }
        public void bar() { System.out.println("this is bar"); }

        // the response to a method this class does not define
        private void noSuchMethod(String name, String... args) {
            System.out.println("tried to handle unknown method " + name);
            if (args.length != 0)
                System.out.println("it had arguments: ('" + String.join("', '", args) + "'" + (args.length == 1 ? "," : "") + ")");
        }

        public void call(String name, String... args) throws Exception {
            try {
                Method m = Example.class.getDeclaredMethod(name);
                m.invoke(this);
            } catch (NoSuchMethodException e) {
                noSuchMethod(name, args);
            }
        }
    }

    public static void main(String[] args) throws Exception {
        Example example = new Example();
        example.call("foo");
        example.call("bar");
        example.call("grill");
        example.call("ding", "dong");
    }
}
