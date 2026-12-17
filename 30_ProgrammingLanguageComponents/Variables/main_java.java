// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    static void show(Object example1, double example2, boolean example3, String example4) {
        System.out.println(example1 + " " + example2 + " " + (example3 ? "True" : "False") + " " + example4);
    }

    public static void main(String[] args) {
        Object example1 = 3;        // RC: int a = 5;
        double example2;            // RC: double b;
        boolean example3 = true;
        String example4 = "hello";  // RC: String x = "test";
        example2 = 3.0;             // RC: b = 3.14;
        show(example1, example2, example3, example4);

        example1 = "goodbye";       // an Object variable can refer to a value of another type
        show(example1, example2, example3, example4);
    }
}
