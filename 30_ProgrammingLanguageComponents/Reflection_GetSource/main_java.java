// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the single-file launcher. See ATTRIBUTION.md.
// Changed: the single-file launcher adds frames of its own below main, so only the frames from this file are printed.
public class Main {

    public static void main(String[] args) {
        new Main().method1();

    }

    public Main() {}

    public void method1() {
        method2();
    }

    public void method2() {
        method3();
    }

    public void method3() {
        Throwable t = new Throwable();
        for ( StackTraceElement ste : t.getStackTrace() ) {
            if ( !"main_java.java".equals(ste.getFileName()) ) continue;
            System.out.printf("File Name   = %s%n", ste.getFileName());
            System.out.printf("Class Name  = %s%n", ste.getClassName());
            System.out.printf("Method Name = %s%n", ste.getMethodName());
            System.out.printf("Line number = %s%n%n", ste.getLineNumber());
        }
    }

}
