// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
import java.util.concurrent.atomic.AtomicLong;

public class Main {
    static long partial(long n, long a1) {
        long acc = 0, r1 = n - a1;
        for (long a2 = a1; a2 <= r1 / 7; a2++) {
            long r2 = r1 - a2, x2 = a1 ^ a2;
            for (long a3 = a2; a3 <= r2 / 6; a3++) {
                long r3 = r2 - a3, x3 = x2 ^ a3;
                for (long a4 = a3; a4 <= r3 / 5; a4++) {
                    long r4 = r3 - a4, x4 = x3 ^ a4;
                    for (long a5 = a4; a5 <= r4 / 4; a5++) {
                        long r5 = r4 - a5, x5 = x4 ^ a5;
                        for (long a6 = a5; a6 <= r5 / 3; a6++) {
                            long r6 = r5 - a6, x6 = x5 ^ a6;
                            for (long a7 = a6; a7 <= r6 / 2; a7++) {
                                long a8 = r6 - a7;
                                acc += x6 ^ a7 ^ a8;
                            }
                        }
                    }
                }
            }
        }
        return acc;
    }

    static void calcN(long n) throws InterruptedException {
        long t1 = System.nanoTime();
        long maxA1 = n / 8;
        AtomicLong next = new AtomicLong(0), total = new AtomicLong(0);
        Thread[] pool = new Thread[Runtime.getRuntime().availableProcessors()];
        for (int i = 0; i < pool.length; i++) {
            pool[i] = new Thread(() -> {
                long sum = 0;
                for (;;) {
                    long a1 = next.incrementAndGet();
                    if (a1 > maxA1) break;
                    sum += partial(n, a1);
                }
                total.addAndGet(sum);
            });
            pool[i].start();
        }
        for (Thread t : pool) t.join();
        System.out.println("n = " + n + ", ans = " + total.get());
        System.err.printf("n = %d, cost = %.6fs%n", n, (System.nanoTime() - t1) / 1e9);
    }

    public static void main(String[] args) throws InterruptedException {
        for (long n : new long[] {100, 160, 300, 400, 500, 600}) calcN(n);
    }
}
