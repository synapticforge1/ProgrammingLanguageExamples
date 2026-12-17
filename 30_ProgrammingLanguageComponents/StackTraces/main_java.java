// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to one file. The trace is shown outermost first as in the original and stops at main: the launcher's own frames (reflection, jdk.internal, the source-file launcher) are left out because they vary by JDK. See ATTRIBUTION.md.
public class Main {
    static void printStackTrace() {
        StackTraceElement[] elems = Thread.currentThread().getStackTrace();

        System.out.println("Stack trace:");
        int top = 0;
        while (!elems[top].getMethodName().equals("main")) top++; // frames above main belong to the launcher
        for (int i = top, j = 2; i >= 2; i--, j += 2) {
            System.out.printf("%" + j + "s%s.%s%n", "",
                    elems[i].getClassName(), elems[i].getMethodName());
        }
    }
    static void inner() {
        printStackTrace();
    }
    static void middle() {
        inner();
    }
    static void outer() {
        middle();
    }
    public static void main(String[] args) {
        outer();
    }
}
