// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.function.Function;

public class Main {
    public static <A,B,C> Function<A,C> compose(Function<B,C> f, Function<A,B> g) {
        return x -> f.apply(g.apply(x));
    }

    public static void main(String[] args) {
        @SuppressWarnings("unchecked")
        Function<Double,Double>[] fs = new Function[] {
            compose(Math::sin, Math::asin),
            compose(Math::cos, Math::acos),
            compose((Double x) -> Math.pow(x, 3.0), (Double x) -> Math.pow(x, 1 / 3.0)),
        };
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < fs.length; i++) {
            if (i > 0) sb.append(", ");
            sb.append(new java.math.BigDecimal(fs[i].apply(0.5)).round(new java.math.MathContext(14, java.math.RoundingMode.HALF_EVEN)).doubleValue()); // 14 significant digits, a tie to the even digit (D74; String.format would round a tie up)
        }
        System.out.println(sb.append("]"));
    }
}
