// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;

public class Main {

    public static void main(String[] args) {
        Vec2 v1 = Vec2.fromSlope(1, 1);
        System.out.println("Pretty print:");
        System.out.println(v1);
        System.out.println();
        System.out.println("Addition:");
        Vec2 v2 = v1.add(v1);
        System.out.println(v2);
        System.out.println();
        System.out.println("Subtraction:");
        System.out.println(v2.sub(v1));
        System.out.println();
        System.out.println("Multiplication:");
        System.out.println(v1.mult(2));
        System.out.println();
        System.out.println("Division:");
        System.out.println(v2.div(2));
    }
}

class Vec2 {
    final double x, y;

    Vec2(double x, double y) {
        this.x = x;
        this.y = y;
    }

    // the vector of the given slope and length, as main_py.py builds it
    static Vec2 fromSlope(double slope, double length) {
        double angle = Math.atan(slope);
        return new Vec2(length * Math.sin(angle), length * Math.cos(angle));
    }

    Vec2 add(Vec2 v) {
        return new Vec2(x + v.x, y + v.y);
    }

    Vec2 sub(Vec2 v) {
        return new Vec2(x - v.x, y - v.y);
    }

    Vec2 div(double val) {
        return new Vec2(x / val, y / val);
    }

    Vec2 mult(double val) {
        return new Vec2(x * val, y * val);
    }

    // 14 significant digits, an exact tie going to the even digit; Double.toString is the shortest form
    static String fmt(double v) {
        return Double.toString(new BigDecimal(v).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    @Override
    public String toString() {
        return "Vector(slope=" + fmt(y / x) + ", length=" + fmt(Math.sqrt(x * x + y * y)) + ")";
    }
}
