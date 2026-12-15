// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
import java.time.ZonedDateTime;

public class Main {
   public static void main(String[] args) {
      var now = ZonedDateTime.now();
      System.err.println(now);
      System.out.println("System time read: year >= 2025: " + (now.getYear() >= 2025));
   }
}
