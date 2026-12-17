// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution shows call forms; the shared functions are defined here. Java has no optional or named
// arguments: overloads and a Map (RC's myMethod(Map) form) stand in; varargs take the variable number.
import java.util.Arrays;
import java.util.Map;
import java.util.function.Function;
import java.util.function.IntUnaryOperator;

public class Main {
    static void fun1() { System.out.println("No arguments"); }

    static void fun2(int i) { System.out.println("One argument = " + i); }

    static void fun3(int i) { fun3(i, 0); }  // overload: default value

    static void fun3(int i, int j) {
        System.out.println("One required argument = " + i + ", one optional argument = " + j);
    }

    static void fun3(Map<String, Integer> params) {  // named arguments as a Map
        fun3(params.get("i"), params.get("j"));
    }

    static void fun4(int... v) { System.out.println("Variable number of arguments = " + Arrays.toString(v)); }

    static int fun5(int i) { return i * i; }

    static int fun6(int i, IntUnaryOperator f) { return f.applyAsInt(i); }

    static double fun7(int i) { return i / 2.0; }

    static Function<String, String> fun8(String x) { return y -> x + " " + y; }

    public static void main(String[] args) {
        fun1();                      // no arguments
        fun2(2);                     // fixed number of arguments, one here
        fun3(3);                     // optional argument, default value used here
        fun4(4, 5, 6);               // variable number of arguments
        fun3(Map.of("j", 8, "i", 7)); // named arguments, order unimportant
        boolean b = false;
        if (b) fun1(); else fun2(9); // statement context
        System.out.println(1 + fun6(4, Main::fun5) + 3);  // first class context within an expression
        System.out.println(fun5(5));                       // obtaining return value
        System.out.println(Math.round(2.6));               // built-in function
        fun1();                      // subroutine (void)
        System.out.println(fun7(11));
        System.out.println(fun8("Hello").apply("world"));
    }
}
