// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated to write an SVG file instead of painting with Swing (D16). See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class Main {
    int[] xi;
    int[] yi; // y in tenths

    public Main(int[] x, int[] y) {
        this.xi = x;
        this.yi = y;
    }

    public void plot(String path) throws IOException {
        StringBuilder sb = new StringBuilder();
        sb.append("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n");
        sb.append("<rect width=\"400\" height=\"300\" fill=\"white\"/>\n");
        sb.append("<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n");
        sb.append("<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n");
        for (int x : xi)
            sb.append("<text x=\"" + (40 + 36 * x) + "\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">" + x + "</text>\n");
        for (int v = 0; v <= 200; v += 50)
            sb.append("<text x=\"34\" y=\"" + (260 - v * 12 / 10 + 4) + "\" font-size=\"11\" text-anchor=\"end\">" + v + "</text>\n");
        sb.append("<polyline fill=\"none\" stroke=\"blue\" points=\"");
        for (int i = 0; i < xi.length; i++)
            sb.append((i > 0 ? " " : "") + (40 + 36 * xi[i]) + "," + (260 - (yi[i] * 12 + 50) / 100));
        sb.append("\"/>\n");
        for (int i = 0; i < xi.length; i++)
            sb.append("<circle cx=\"" + (40 + 36 * xi[i]) + "\" cy=\"" + (260 - (yi[i] * 12 + 50) / 100) + "\" r=\"3\" fill=\"red\"/>\n");
        sb.append("</svg>\n");
        Files.writeString(Path.of(path), sb.toString());
    }

    public static void main(String[] args) throws IOException {
        int[] x = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};
        // y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
        int[] y = {27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800};
        new Main(x, y).plot("plot.svg");
        System.out.println("Wrote plot.svg with " + x.length + " points");
    }
}
