// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to work in work_java/ (D82); Java's %g keeps trailing zeros, so formatG builds C's %g from %e; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import java.io.*;
import java.util.Locale;

public class Main {
    static void removeAll(File f) {
        File[] kids = f.listFiles();
        if (kids != null) for (File k : kids) removeAll(k);
        f.delete();
    }

    // Windows can briefly hold a deleted file, so removal retries.
    static void removeWork(File work) throws InterruptedException {
        for (int i = 0; i < 50; i++) {
            removeAll(work);
            if (!work.exists()) return;
            Thread.sleep(20);
        }
        throw new IllegalStateException("cannot remove work_java");
    }

    static String strip(String s) {
        return s.contains(".") ? s.replaceAll("0+$", "").replaceAll("\\.$", "") : s;
    }

    // C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
    static String formatG(double v, int prec) {
        String[] parts = String.format(Locale.ROOT, "%." + (prec - 1) + "e", v).split("e");
        int exp = Integer.parseInt(parts[1]);
        if (exp < -4 || exp >= prec) {
            return strip(parts[0]) + "e" + (exp < 0 ? "-" : "+") + (Math.abs(exp) < 10 ? "0" : "") + Math.abs(exp);
        }
        return strip(String.format(Locale.ROOT, "%." + (prec - 1 - exp) + "f", v));
    }

    public static void writeDat(String filename, double[] x, double[] y,
                                int xprecision, int yprecision)
        throws IOException {
        assert x.length == y.length;
        PrintWriter out = new PrintWriter(filename);
        for (int i = 0; i < x.length; i++)
            out.print(formatG(x[i], xprecision) + "\t" + formatG(y[i], yprecision) + "\n");
        out.close();
    }

    public static void main(String[] args) throws InterruptedException {
        File work = new File("work_java");
        removeWork(work);
        work.mkdir();
        double[] x = {1, 2, 3, 1e11};
        double[] y = new double[x.length];
        for (int i = 0; i < x.length; i++)
            y[i] = Math.sqrt(x[i]);
        
        try {
            writeDat("work_java/sqrt.dat", x, y, 3, 5);
        } catch (IOException e) {
            System.err.println("writeDat: exception: "+e);
        }

        try {
            BufferedReader br = new BufferedReader(new FileReader("work_java/sqrt.dat"));
            String line;
            while ((line = br.readLine()) != null)
                System.out.println(line);
            br.close();
        } catch (IOException e) { }
        removeWork(work);
    }
}
