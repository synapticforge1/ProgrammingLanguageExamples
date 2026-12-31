// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for LDC 1.43 (contract syntax). See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each, instead of printing PostScript. Stops when no point changes its cluster.
import std.stdio, std.math, std.typecons;

enum xBox = 300, yBox = 200, stdv = 30;

struct Minstd {
    long state = 1;

    long next() pure nothrow @nogc {
        state = state * 48271 % 2147483647;
        return state;
    }

    double uniform() pure nothrow @nogc {
        return next / 2147483647.0;
    }

    size_t index(in size_t n) pure nothrow @nogc {
        return cast(size_t)(next % n);
    }

    double gauss(in double mean, in double stdv) pure nothrow @nogc {
        long total = 0;
        foreach (immutable _; 0 .. 12)
            total += next;
        return mean + stdv * (total / 2147483647.0 - 6);
    }
}

double toGrid(in double v) {
    return floor(v * 16 + 0.5) / 16;
}

struct Point {
    double x, y; // Or float.
    size_t cluster;
}

/// The points, normally distributed around one random origin per cluster.
Point[] generatePoints(in size_t nPoints,
                       ClusterCenter[] origins,
                       ref Minstd rnd)
in {
    assert(nPoints > 0);
    assert(origins.length > 0);
} out(result) {
    assert(result.length == nPoints);
    foreach (const ref p; result)
        assert(!p.x.isNaN && !p.y.isNaN);
} do {
    Point[] points;
    points.reserve(nPoints);

    foreach (immutable i, ref o; origins) {
        o.x = rnd.uniform * xBox;
        o.y = rnd.uniform * yBox;
        foreach (immutable _; 0 .. nPoints / origins.length) {
            immutable x = toGrid(rnd.gauss(o.x, stdv));
            immutable y = toGrid(rnd.gauss(o.y, stdv));
            points ~= Point(x, y, i);
        }
    }

    return points;
}


struct ClusterCenter {
    double x, y;
    void opAssign(in Point p) pure nothrow @nogc {
        this.x = p.x;
        this.y = p.y;
    }
}


const(ClusterCenter)[] lloyd(Point[] points,
                             in size_t nclusters,
                             ref Minstd rnd)
in {
    assert(points.length >= nclusters);
    assert(nclusters > 0);
    foreach (const ref p; points)
        assert(!p.x.isNaN && !p.y.isNaN);
} out(result) {
    assert(result.length == nclusters);
    foreach (const ref cc; result)
        assert(!cc.x.isNaN && !cc.y.isNaN);
} do {
    /// Distance and index of the closest cluster center.
    static Tuple!(size_t, double)
    nearestClusterCenter(in Point point,
                         in ClusterCenter[] centers) pure nothrow @nogc
    in {
        assert(centers.length > 0);
    } out(result) {
        assert(result[0] < centers.length);
    } do {
        static double sqrDistance2D(in ClusterCenter a,
                                    in Point b) pure nothrow @nogc {
            return (a.x - b.x) ^^ 2 + (a.y - b.y) ^^ 2;
        }

        size_t minIndex = point.cluster;
        double minDist = double.max;

        foreach (immutable i, const ref cc; centers) {
            immutable d = sqrDistance2D(cc, point);
            if (minDist > d) {
                minDist = d;
                minIndex = i;
            }
        }

        return tuple(minIndex, minDist);
    }


    static void kMeansPP(Point[] points,
                         ClusterCenter[] centers,
                         ref Minstd rnd)
    in {
        assert(points.length >= centers.length);
        assert(centers.length > 0);
    } do {
        centers[0] = points[rnd.index($)];
        auto d = new double[points.length];

        foreach (immutable i; 1 .. centers.length) {
            double sum = 0;
            foreach (immutable j, const ref p; points) {
                d[j] = nearestClusterCenter(p, centers[0 .. i])[1];
                sum += d[j];
            }

            sum = rnd.uniform * sum;

            foreach (immutable j, immutable dj; d) {
                sum -= dj;
                if (sum > 0)
                    continue;
                centers[i] = points[j];
                break;
            }
        }

        foreach (ref p; points)
            p.cluster = nearestClusterCenter(p, centers)[0];
    }


    auto centers = new ClusterCenter[nclusters];
    kMeansPP(points, centers, rnd);
    auto clusterSizes = new size_t[centers.length];

    size_t changed;
    do {
        // Find clusters centroids.
        centers[] = ClusterCenter(0, 0);
        clusterSizes[] = 0;

        foreach (immutable i, const ref p; points)
            with (centers[p.cluster]) {
                clusterSizes[p.cluster]++;
                x += p.x;
                y += p.y;
            }

        foreach (immutable i, ref cc; centers) {
            if (clusterSizes[i] == 0)
                continue; // An empty cluster has no centroid.
            cc.x /= clusterSizes[i];
            cc.y /= clusterSizes[i];
        }

        // Find closest centroid of each point.
        changed = 0;
        foreach (ref p; points) {
            immutable minI = nearestClusterCenter(p, centers)[0];
            if (minI != p.cluster) {
                changed++;
                p.cluster = minI;
            }
        }
    } while (changed > 0);

    return centers;
}


void writePpm(in Point[] points, in size_t nclusters, in string name, ref Minstd rnd) {
    enum W = xBox + 2 * stdv;
    enum H = yBox + 2 * stdv;

    auto colors = new int[3][nclusters];
    foreach (ref color; colors)
        foreach (ref v; color)
            v = cast(int)rnd.index(10);

    auto image = new int[3][W * H];
    foreach (ref pixel; image)
        pixel[] = 9;
    foreach (const ref p; points) {
        immutable x = cast(int)floor(p.x) + stdv;
        immutable y = cast(int)floor(yBox - p.y) + stdv;
        if (x >= 0 && x < W && y >= 0 && y < H)
            image[y * W + x] = colors[p.cluster];
    }

    auto f = File(name, "wb");
    f.writef("P3\n%d %d\n9\n", W, H);
    int checksum = 0;
    foreach (immutable y; 0 .. H) {
        f.writef("%(%(%d %) %)\n", image[y * W .. (y + 1) * W]);
        foreach (const ref color; image[y * W .. (y + 1) * W])
            foreach (immutable v; color)
                checksum = (checksum * 31 + v) % 1_000_003;
    }
    writefln("Wrote %s: %dx%d, checksum %d", name, W, H, checksum);
}


void main() {
    enum size_t nPoints = 30_000;
    enum size_t nClusters = 6; // k.
    Minstd rnd;

    auto origins = new ClusterCenter[nClusters];
    auto points = generatePoints(nPoints, origins, rnd);
    writePpm(points, nClusters, "origin.ppm", rnd);
    writeln("\nData set origins:\n    x      y");
    foreach (const ref o; origins)
        writefln("%5.1f  %5.1f", o.x, o.y);

    const clusterCenters = lloyd(points, nClusters, rnd);

    writeln("\nCluster centroids, mean distance from centroid, number of points:");
    writeln("    x      y  distance  points");
    auto dist = new double[nClusters];
    dist[] = 0;
    auto sizes = new size_t[nClusters];
    foreach (const ref p; points) {
        immutable c = clusterCenters[p.cluster];
        dist[p.cluster] += hypot(p.x - c.x, p.y - c.y);
        sizes[p.cluster]++;
    }
    foreach (immutable i, const ref c; clusterCenters)
        writefln("%5.1f  %5.1f  %8.1f  %6d", c.x, c.y, sizes[i] ? dist[i] / sizes[i] : 0.0, sizes[i]);
    writeln;
    writePpm(points, nClusters, "clusters.ppm", rnd);
}
