// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args) {
        ClassWithMethod varName = new ClassWithMethod();
        varName.methodName("Hello instance world!");
        ClassWithStaticMethod.staticMethodName("Hello static world!");
    }
}

class ClassWithStaticMethod {
    static void staticMethodName(String s) {
        System.out.println(s);
    }
}

class ClassWithMethod {
    void methodName(String s) {
        System.out.println(s);
    }
}
