// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The RC code throws for a negative n; this one catches that and prints None.
public class Main {
    public static long fib(int n) {
        if (n < 0)
            throw new IllegalArgumentException("n can not be a negative number");

        return new Object() {
            private long fibInner(int n) {
                return (n < 2) ? n : (fibInner(n - 1) + fibInner(n - 2));
            }
        }.fibInner(n);
    }

    public static void main(String[] args) {
        for (int n : new int[] {-1, 0, 1, 2, 3, 4, 5, 10}) {
            try {
                System.out.println("Fib(" + n + ") = " + fib(n));
            } catch (IllegalArgumentException e) {
                System.out.println("Fib(" + n + ") = None");
            }
        }
    }
}
