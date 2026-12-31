// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (the Rosetta Code Java solution keeps coordinates, not indexes, in its faces, so it cannot print the shared points and faces listing). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.Arrays;

public class Main {

    // 14 significant digits, an exact tie going to the even digit (D74); Double.toString is the shortest form
    static String fmt(double x) {
        if (x == 0) return "0.0";
        return Double.toString(new BigDecimal(x).round(new MathContext(14, RoundingMode.HALF_EVEN)).doubleValue());
    }

    static double[][] points;
    static int[][] faces;

    // one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
    static void subdivide() {
        int np = points.length, nf = faces.length;

        // face point: average of the face's points
        double[][] fp = new double[nf][3];
        for (int f = 0; f < nf; f++)
            for (int j = 0; j < 3; j++) {
                double s = 0.0;
                for (int k = 0; k < 4; k++) s += points[faces[f][k]][j];
                fp[f][j] = s / 4;
            }

        // edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
        int[] keys = new int[4 * nf];
        int nk = 0;
        for (int f = 0; f < nf; f++)
            for (int k = 0; k < 4; k++) {
                int a = faces[f][k], b = faces[f][(k + 1) % 4];
                keys[nk++] = (Math.min(a, b) * 1000 + Math.max(a, b)) * 1000 + f;
            }
        Arrays.sort(keys);
        int[] elo = new int[nk], ehi = new int[nk], ef1 = new int[nk], ef2 = new int[nk];
        double[][] ec = new double[nk][3], ep = new double[nk][3];
        int ne = 0;
        for (int i = 0; i < nk; ) {
            elo[ne] = keys[i] / 1000000;
            ehi[ne] = keys[i] / 1000 % 1000;
            ef1[ne] = keys[i] % 1000;
            if (i + 1 < nk && keys[i + 1] / 1000 == keys[i] / 1000) {
                ef2[ne] = keys[i + 1] % 1000;
                i += 2;
            } else {
                ef2[ne] = -1;
                i += 1;
            }
            int f2 = ef2[ne] < 0 ? ef1[ne] : ef2[ne];
            for (int j = 0; j < 3; j++) {
                double s = points[elo[ne]][j] + points[ehi[ne]][j];
                ec[ne][j] = s / 2;
                double t = fp[ef1[ne]][j] + fp[f2][j];
                double cfp = t / 2;
                double u = ec[ne][j] + cfp;
                ep[ne][j] = u / 2;
            }
            ne++;
        }

        // sums of the face points and of the edge centers around each point
        double[][] tf = new double[np][3], te = new double[np][3];
        int[] cf = new int[np], ce = new int[np];
        for (int f = 0; f < nf; f++)
            for (int k = 0; k < 4; k++) {
                int v = faces[f][k];
                for (int j = 0; j < 3; j++) tf[v][j] = tf[v][j] + fp[f][j];
                cf[v]++;
            }
        for (int e = 0; e < ne; e++)
            for (int v : new int[] {elo[e], ehi[e]}) {
                for (int j = 0; j < 3; j++) te[v][j] = te[v][j] + ec[e][j];
                ce[v]++;
            }

        // new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
        double[][] np2 = new double[np + nf + ne][];
        for (int v = 0; v < np; v++) {
            double n = cf[v];
            double m1 = (n - 3.0) / n, m2 = 1.0 / n, m3 = 2.0 / n;
            np2[v] = new double[3];
            for (int j = 0; j < 3; j++) {
                double afp = tf[v][j] / cf[v];
                double ame = te[v][j] / ce[v];
                double p1 = points[v][j] * m1;
                double p2 = afp * m2;
                double p3 = ame * m3;
                double p4 = p1 + p2;
                np2[v][j] = p4 + p3;
            }
        }
        for (int f = 0; f < nf; f++) np2[np + f] = fp[f];
        for (int e = 0; e < ne; e++) np2[np + nf + e] = ep[e];

        // each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
        int[][] nfaces = new int[4 * nf][];
        for (int f = 0; f < nf; f++) {
            int[] q = new int[4], ed = new int[4];
            for (int k = 0; k < 4; k++) {
                int a = faces[f][k], b = faces[f][(k + 1) % 4];
                int lo = Math.min(a, b), hi = Math.max(a, b);
                q[k] = a;
                ed[k] = -1;
                for (int e = 0; e < ne; e++)
                    if (elo[e] == lo && ehi[e] == hi) { ed[k] = np + nf + e; break; }
            }
            for (int k = 0; k < 4; k++)
                nfaces[4 * f + k] = new int[] {q[k], ed[k], np + f, ed[(k + 3) % 4]};
        }
        points = np2;
        faces = nfaces;
    }

    public static void main(String[] args) {
        points = new double[][] {
            {-1.0, 1.0, 1.0}, {-1.0, -1.0, 1.0}, {1.0, -1.0, 1.0}, {1.0, 1.0, 1.0},
            {1.0, -1.0, -1.0}, {1.0, 1.0, -1.0}, {-1.0, -1.0, -1.0}, {-1.0, 1.0, -1.0}
        };
        faces = new int[][] {
            {0, 1, 2, 3}, {3, 2, 4, 5}, {5, 4, 6, 7}, {7, 0, 3, 5}, {7, 6, 1, 0}, {6, 1, 2, 4}
        };
        StringBuilder out = new StringBuilder();
        out.append("Catmull-Clark subdivision of a cube, 2 iterations\n");
        for (int i = 0; i < 2; i++) {
            subdivide();
            out.append("iteration " + (i + 1) + ": " + points.length + " points, " + faces.length + " faces\n");
        }
        out.append("points\n");
        for (int i = 0; i < points.length; i++)
            out.append(i + " " + fmt(points[i][0]) + " " + fmt(points[i][1]) + " " + fmt(points[i][2]) + "\n");
        out.append("faces\n");
        for (int i = 0; i < faces.length; i++)
            out.append(i + " " + faces[i][0] + " " + faces[i][1] + " " + faces[i][2] + " " + faces[i][3] + "\n");
        System.out.print(out);
    }
}
