// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import static java.lang.System.out;

public class Main {

    // Exact rounding of the double value (String.format rounds the shortest decimal form half-up instead).
    static String f3(double x) {
        return new BigDecimal(x).setScale(3, RoundingMode.HALF_EVEN).toPlainString();
    }

    public static void main(String[] args) throws Exception {
        Locale.setDefault(Locale.US);
        Metrics metrics = new Metrics();

        int dataGap = 0;
        try (Scanner lines = new Scanner(new File("rsc/readings.txt"))) {
            while (lines.hasNextLine()) {

                double lineTotal = 0.0;
                int linePairs = 0;
                int lineInvalid = 0;
                String lineDate;

                String text = lines.nextLine();
                if (text.trim().isEmpty())
                    continue;
                try (Scanner line = new Scanner(text)) {

                    lineDate = line.next();

                    while (line.hasNext()) {
                        final double value = line.nextDouble();
                        if (line.nextInt() <= 0) {
                            dataGap++;
                            lineInvalid++;
                            continue;
                        }
                        lineTotal += value;
                        linePairs++;

                        metrics.addDataGap(dataGap, lineDate);
                        dataGap = 0;
                    }
                }
                metrics.addLine(lineTotal, linePairs);
                metrics.lineResult(lineDate, lineInvalid, linePairs, lineTotal);
                metrics.lastDate = lineDate;
            }
            metrics.addDataGap(dataGap, metrics.lastDate);
            metrics.report();
        }
    }

    private static class Metrics {
        private String gapEndDate;
        private String lastDate;
        private int maxDataGap = -1;
        private double total;
        private int pairs;

        void addLine(double tot, double prs) {
            total += tot;
            pairs += prs;
        }

        void addDataGap(int gap, String end) {
            if (gap > maxDataGap) {
                maxDataGap = gap;
                gapEndDate = end;
            }
        }

        void lineResult(String date, int invalid, int prs, double tot) {
            out.printf("Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7s  Line_avg: %7s%n",
                    date, invalid, prs, f3(tot), f3((prs > 0) ? tot / prs : 0.0));
        }

        void report() {
            out.printf("%nFile     = readings.txt%n");
            out.printf("Total    = %7s%n", f3(total));
            out.printf("Readings = %d%n", pairs);
            out.printf("Average  = %-7s%n", f3(total / pairs));
            out.printf("%nMaximum run of %d consecutive false readings%n", maxDataGap);
            out.printf("ends at line starting with date: %s%n", gapEndDate);
        }
    }
}
