// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The assert statement is checked only when the JVM runs with -ea; the explicit throw below is always checked.
public class Main {
  public static void main(String[] args) {
    int valueA = 42, valueB = 42;
    assert valueA == valueB : "valueA is not 42";
    if (valueA != valueB)
        throw new AssertionError();
    System.out.println("Assertion passed: the value is 42");
  }
}
