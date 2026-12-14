// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    record Point(double x, double y) { }

    public static void main(String[] args) {
        Point point = new Point(1.0, 2.5);
        double x = point.x();
        double y = point.y();
        System.out.println("x=" + x + ", y=" + y);
    }
}
