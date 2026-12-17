// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.lang.reflect.Method;

public class Main {
  public static void main(String[] args) throws Exception {
    Object example = new Example();
    String name = "foo";
    Class<?> clazz = example.getClass();
    Method meth = clazz.getMethod(name, int.class);
    Object result = meth.invoke(example, 5); // result is int wrapped in an object (Integer)
    System.out.println(result);        // prints "47"
  }
}

class Example {
  public int foo(int x) {
    return 42 + x;
  }
}
