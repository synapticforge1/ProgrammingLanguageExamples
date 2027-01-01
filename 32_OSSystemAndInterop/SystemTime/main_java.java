// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
import java.time.ZoneOffset;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;

public class Main {
   public static void main(String[] args) {
      var now = ZonedDateTime.now(ZoneOffset.UTC);
      System.err.println(now.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss 'UTC'")));
      System.out.println("System time read: year >= 2025: " + (now.getYear() >= 2025));
   }
}
