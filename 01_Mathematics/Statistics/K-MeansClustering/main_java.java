// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each. Corrected here: kpp stops at the chosen point, centroids add up y, a point counts as changed only when its group changes; stops when none does.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import java.util.Locale;

public class Main {
    static final int K = 6, POINTS = 30000, X_BOX = 300, Y_BOX = 200, STDV = 30;
    static final int WIDTH = X_BOX + 2 * STDV, HEIGHT = Y_BOX + 2 * STDV;

    public static void main(String[] args) throws IOException {
        Minstd rand = new Minstd();
        Point[] origins = new Point[K];
        Point[] points = Point.getRandomNormalData(origins, POINTS, rand);
        writePpm(points, "origin.ppm", rand);
        System.out.print("\nData set origins:\n    x      y\n");
        for (Point o : origins) {
            System.out.print(String.format(Locale.ROOT, "%5.1f  %5.1f\n", o.x, o.y));
        }

        KMeansWithKpp clustering = new KMeansWithKpp(points, K, rand);
        clustering.kMeans(100);

        System.out.print("\nCluster centroids, mean distance from centroid, number of points:\n");
        System.out.print("    x      y  distance  points\n");
        double[] dist = new double[K];
        for (Point p : points) {
            Point c = clustering.centroids[p.group];
            dist[p.group] += Math.hypot(p.x - c.x, p.y - c.y);
        }
        for (int i = 0; i < K; i++) {
            Point c = clustering.centroids[i];
            System.out.print(String.format(Locale.ROOT, "%5.1f  %5.1f  %8.1f  %6d\n",
                c.x, c.y, c.group == 0 ? 0.0 : dist[i] / c.group, c.group));
        }
        System.out.print("\n");
        writePpm(points, "clusters.ppm", rand);
    }

    static void writePpm(Point[] points, String name, Minstd rand) throws IOException {
        int[][] colors = new int[K][3];
        for (int[] c : colors) {
            for (int i = 0; i < 3; i++) c[i] = rand.nextInt(10);
        }
        int[][] image = new int[WIDTH * HEIGHT][];
        Arrays.fill(image, new int[] {9, 9, 9});
        for (Point p : points) {
            int x = (int) Math.floor(p.x) + STDV;
            int y = (int) Math.floor(Y_BOX - p.y) + STDV;
            if (x >= 0 && x < WIDTH && y >= 0 && y < HEIGHT) image[y * WIDTH + x] = colors[p.group];
        }
        StringBuilder out = new StringBuilder("P3\n" + WIDTH + " " + HEIGHT + "\n9\n");
        int checksum = 0;
        for (int i = 0; i < image.length; i++) {
            int[] c = image[i];
            out.append(c[0]).append(' ').append(c[1]).append(' ').append(c[2]).append((i + 1) % WIDTH == 0 ? '\n' : ' ');
            for (int v : c) checksum = (checksum * 31 + v) % 1000003;
        }
        Files.writeString(Path.of(name), out);
        System.out.print("Wrote " + name + ": " + WIDTH + "x" + HEIGHT + ", checksum " + checksum + "\n");
    }
}

/** The shared generator, with the method names of java.util.Random. */
class Minstd {
    private long state = 1;

    long next() {
        state = state * 48271 % 2147483647;
        return state;
    }

    int nextInt(int n) {
        return (int) (next() % n);
    }

    double nextDouble() {
        return next() / 2147483647.0;
    }

    double nextGaussian() {
        long total = 0;
        for (int i = 0; i < 12; i++) total += next();
        return total / 2147483647.0 - 6;
    }
}

class KMeansWithKpp {
    // Variables Needed
    public Point[] points;
    public Point[] centroids;
    Minstd rand;
    public int n;
    public int k;

    KMeansWithKpp(Point[] p, int clusters, Minstd generator) {
        points = p;
        n = p.length;
        k = Math.max(1, clusters);
        centroids = new Point[k];
        rand = generator;
    }

    private static double distance(Point a, Point b) {
        return (a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y);
    }

    private static int nearest(Point pt, Point[] others, int len) {
        double minD = Double.MAX_VALUE;
        int index = pt.group;
        len = Math.min(others.length, len);
        double dist;
        for (int i = 0; i < len; i++) {
            if (minD > (dist = distance(pt, others[i]))) {
                minD = dist;
                index = i;
            }
        }
        return index;
    }

    private static double nearestDistance(Point pt, Point[] others, int len) {
        double minD = Double.MAX_VALUE;
        len = Math.min(others.length, len);
        double dist;
        for (int i = 0; i < len; i++) {
            if (minD > (dist = distance(pt, others[i]))) {
                minD = dist;
            }
        }
        return minD;
    }

    private void kpp() {
        for (int i = 0; i < k; i++) centroids[i] = new Point();
        Point first = points[rand.nextInt(n)];
        centroids[0].x = first.x;
        centroids[0].y = first.y;
        double[] dist = new double[n];
        for (int i = 1; i < k; i++) {
            double sum = 0;
            for (int j = 0; j < n; j++) {
                dist[j] = nearestDistance(points[j], centroids, i);
                sum += dist[j];
            }
            sum = rand.nextDouble() * sum;
            for (int j = 0; j < n; j++) {
                if ((sum -= dist[j]) > 0)
                    continue;
                centroids[i].x = points[j].x;
                centroids[i].y = points[j].y;
                break;
            }
        }
        for (int i = 0; i < n; i++) {
            points[i].group = nearest(points[i], centroids, k);
        }
    }

    public void kMeans(int maxTimes) {
        if (k == 1 || n <= 0) {
            return;
        }
        if (k >= n) {
            for (int i = 0; i < n; i++) {
                points[i].group = i;
            }
            return;
        }
        maxTimes = Math.max(1, maxTimes);
        int changed;
        int minIndex;
        kpp();
        do {
            for (Point c : centroids) {
                c.x = 0.0;
                c.y = 0.0;
                c.group = 0;
            }
            for (Point pt : points) {
                centroids[pt.group].x += pt.x;
                centroids[pt.group].y += pt.y;
                centroids[pt.group].group++;
            }
            for (Point c : centroids) {
                if (c.group == 0)
                    continue; // an empty cluster has no centroid
                c.x /= c.group;
                c.y /= c.group;
            }
            changed = 0;
            for (Point pt : points) {
                minIndex = nearest(pt, centroids, k);
                if (minIndex != pt.group) {
                    changed++;
                    pt.group = minIndex;
                }
            }
            maxTimes--;
        } while (changed > 0 && maxTimes > 0);
    }
}

// A class for point(x,y) in plane

class Point {
    public double x;
    public double y;
    public int group;

    Point() {
        x = y = 0.0;
        group = 0;
    }

    private static double toGrid(double v) {
        return Math.floor(v * 16 + 0.5) / 16;
    }

    /*
      Picks an origin for each cluster in the box and generates random points,
      normally distributed around the origins
     */
    public static Point[] getRandomNormalData(Point[] origins, int size, Minstd rand) {
        Point[] data = new Point[size];
        int n = 0;
        for (int i = 0; i < origins.length; i++) {
            Point o = origins[i] = new Point();
            o.x = rand.nextDouble() * Main.X_BOX;
            o.y = rand.nextDouble() * Main.Y_BOX;
            for (int j = 0; j < size / origins.length; j++) {
                Point p = data[n++] = new Point();
                p.x = toGrid(o.x + Main.STDV * rand.nextGaussian());
                p.y = toGrid(o.y + Main.STDV * rand.nextGaussian());
                p.group = i;
            }
        }
        return data;
    }
}
