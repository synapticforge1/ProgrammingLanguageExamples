// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
import java.util.function.Function;

public interface YCombinator {
  interface RecursiveFunction<F> extends Function<RecursiveFunction<F>, F> { }
  public static <A,B> Function<A,B> Y(Function<Function<A,B>, Function<A,B>> f) {
    RecursiveFunction<Function<A,B>> r = w -> f.apply(x -> w.apply(w).apply(x));
    return r.apply(r);
  }

  public static void main(String... arguments) {
    Function<Integer,Integer> fib = Y(f -> n ->
      (n <= 2)
        ? 1
        : (f.apply(n - 1) + f.apply(n - 2))
    );
    Function<Integer,Integer> fac = Y(f -> n ->
      (n <= 1)
        ? 1
        : (n * f.apply(n - 1))
    );

    StringBuilder sb = new StringBuilder("Factorial(1..10)   : ");
    for (int i = 1; i <= 10; i++) sb.append(i > 1 ? "  " : "").append(fac.apply(i));
    sb.append("\nFibonacci(1..10)   : ");
    for (int i = 1; i <= 10; i++) sb.append(i > 1 ? "  " : "").append(fib.apply(i));
    System.out.println(sb);
  }
}
