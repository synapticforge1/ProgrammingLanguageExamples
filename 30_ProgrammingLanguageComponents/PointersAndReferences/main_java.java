// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added for the shared test data. See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.function.Consumer;

public class Main {
    public static class Foo { public int x = 0; }

    public static void main(String[] args) {
        Foo d = new Foo();
        d.x = 10;
        System.out.println(d.x);

        Consumer<String> a = s -> System.out.println(s);
        @SuppressWarnings("unchecked")
        Consumer<String>[] b = new Consumer[1];
        b[0] = a; // a reference to a function object in an array
        b[0].accept("foo");

        Foo var = new Foo();
        var.x = 3;
        Foo pointer = var; // another reference to the object that var refers to
        System.out.println("var = " + var.x + ", *pointer = " + pointer.x);
        pointer.x = 42;
        System.out.println("after *pointer = 42: var = " + var.x);
        Foo other = new Foo();
        other.x = 7;
        pointer = other;
        System.out.println("pointer rebound to other: *pointer = " + pointer.x);

        int[] array = {1, 2, 3, 7};
        int offset = 3; // Java has no pointer arithmetic: an index plays the offset
        System.out.println("element 4 through an array pointer: " + array[offset]);

        Foo x = new Foo();
        Foo alias = x; // this declares another reference to point to the same object
        x.x = 5;
        System.out.println("alias of an object sees the change: " + alias.x);

        int[] arr = {1, 2, 3};
        int[] same = arr;
        arr[0] = 99;
        int[] copy = arr.clone();
        arr[1] = 77;
        System.out.println("arr = " + join(arr) + ", alias = " + join(same) + ", copy = " + join(copy));

        pointer = null;
        System.out.println("pointer is null: " + (pointer == null));
    }

    static String join(int[] v) {
        return Arrays.toString(v).replaceAll("[\\[\\],]", "");
    }
}
