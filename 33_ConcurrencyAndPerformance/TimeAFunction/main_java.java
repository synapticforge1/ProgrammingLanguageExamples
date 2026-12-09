// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (the functions of main_py.py; times go to stderr). See ATTRIBUTION.md.
import java.lang.management.ManagementFactory;
import java.lang.management.ThreadMXBean;
import java.util.ArrayList;
import java.util.List;
import java.util.function.Supplier;

public class Main {
   static final int REPS = 10000;
   static long sink;

   static void nothing() {}

   static int identity(int x) { return x; }

   static List<Integer> qsort(List<Integer> l) {
      if (l.size() <= 1) return l;
      List<Integer> lt = new ArrayList<>(), ge = new ArrayList<>();
      for (int i = 1; i < l.size(); i++) (l.get(i) < l.get(0) ? lt : ge).add(l.get(i));
      List<Integer> out = new ArrayList<>(qsort(lt));
      out.add(l.get(0));
      out.addAll(qsort(ge));
      return out;
   }

   static List<Integer> range(int n) {
      List<Integer> v = new ArrayList<>();
      for (int i = 0; i < n; i++) v.add(i);
      return v;
   }

   // microseconds per call of f, measured with the thread's CPU time as in the Rosetta Code solution
   static double usec(ThreadMXBean threadMX, Runnable f) {
      long start = threadMX.getCurrentThreadCpuTime();
      for (int r = 0; r < REPS; r++) f.run();
      long end = threadMX.getCurrentThreadCpuTime();
      return (end - start) / 1000.0 / REPS;
   }

   public static void main(String[] args) {
      final ThreadMXBean threadMX = ManagementFactory.getThreadMXBean();
      threadMX.setThreadCpuTimeEnabled(true);

      System.out.println("nothing() -> none");
      System.err.println("nothing() takes " + usec(threadMX, () -> nothing()) + " microseconds per call");
      System.out.println("identity(1) -> " + identity(1));
      System.err.println("identity(1) takes " + usec(threadMX, () -> sink += identity(1)) + " microseconds per call");
      System.out.println("pow(2, 30) -> " + (long) Math.pow(2, 30));
      System.err.println("pow(2, 30) takes " + usec(threadMX, () -> sink += (long) Math.pow(2, 30)) + " microseconds per call");
      for (int n = 0; n < 10; n++) {
         final int len = n;
         System.out.println("qsort(range(" + n + ")) -> " + qsort(range(n)));
         System.err.println("qsort(range(" + n + ")) takes " + usec(threadMX, () -> sink += qsort(range(len)).size()) + " microseconds per call");
      }
   }
}
