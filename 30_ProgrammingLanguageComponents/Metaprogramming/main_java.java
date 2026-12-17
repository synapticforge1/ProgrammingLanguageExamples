// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_kt.kt (Rosetta Code has no Java solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Java has no macros; its conventional metaprogramming is annotations plus reflection (and annotation processors,
// which a single-file launch cannot run). The program finds the methods marked @Command at run time and calls them.
import java.lang.annotation.*;
import java.lang.reflect.Method;
import java.util.*;

public class Main {
    @Retention(RetentionPolicy.RUNTIME)
    @Target(ElementType.METHOD)
    @interface Command { String value(); }

    public static class Tools {
        @Command("double") public int twice(int x) { return 2 * x; }
        @Command("square") public int sq(int x) { return x * x; }
        public int notACommand(int x) { return -x; }
    }

    public static void main(String[] args) throws Exception {
        Map<String, Method> table = new TreeMap<>();
        for (Method m : Tools.class.getDeclaredMethods()) {
            Command c = m.getAnnotation(Command.class);
            if (c != null) table.put(c.value(), m);
        }
        Tools t = new Tools();
        for (Map.Entry<String, Method> e : table.entrySet())
            System.out.println(e.getKey() + "(7) -> " + e.getValue().invoke(t, 7) + "  [method " + e.getValue().getName() + "]");
    }
}
