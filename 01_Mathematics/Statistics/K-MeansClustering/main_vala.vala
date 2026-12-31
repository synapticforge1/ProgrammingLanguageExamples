// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
int64 state = 1;

int64 next_state () {
    state = state * 48271 % 2147483647;
    return state;
}

double rand_float () {
    return next_state () / 2147483647.0;
}

int rand_int (int n) {
    return (int) (next_state () % n);
}

double gauss (double mean, int stdv) {
    int64 total = 0;
    for (int i = 0; i < 12; i++) total += next_state ();
    return mean + stdv * (total / 2147483647.0 - 6);
}

double to_grid (double v) {
    return Math.floor (v * 16 + 0.5) / 16;
}

struct Mean {
    double x;
    double y;
}

struct Point {
    double x;
    double y;
    int c; // cluster number
}

// The index of the nearest of the first n means to a given point; d_min is the distance to it.
int nearest (Point p, Mean[] mean, int n, out double d_min) {
    int i_min = 0;
    d_min = Math.hypot (p.x - mean[0].x, p.y - mean[0].y);
    for (int i = 1; i < n; i++) {
        double d = Math.hypot (p.x - mean[i].x, p.y - mean[i].y);
        if (d < d_min) {
            d_min = d;
            i_min = i;
        }
    }
    return i_min;
}

// The ++ part: generates the initial means for the k-means algorithm.
Mean[] kmpp_seeds (int k, Point[] data) {
    var s = new Mean[k];
    int first = rand_int (data.length);
    s[0] = { data[first].x, data[first].y };
    var d2 = new double[data.length];
    for (int i = 1; i < k; i++) {
        double sum = 0;
        for (int n = 0; n < data.length; n++) {
            double d_min;
            nearest (data[n], s, i, out d_min);
            d2[n] = d_min * d_min;
            sum += d2[n];
        }
        double target = rand_float () * sum;
        int j = 0;
        for (sum = d2[0]; sum < target; sum += d2[j]) j++;
        s[i] = { data[j].x, data[j].y };
    }
    return s;
}

// The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.
Mean[] centroids (int k, Point[] data, out int[] len) {
    var mean = new Mean[k];
    len = new int[k];
    foreach (var p in data) {
        mean[p.c].x += p.x;
        mean[p.c].y += p.y;
        len[p.c]++;
    }
    for (int i = 0; i < k; i++) {
        if (len[i] == 0) continue;
        mean[i].x /= len[i];
        mean[i].y /= len[i];
    }
    return mean;
}

// Lloyd's algorithm
void k_means (Point[] data, Mean[] seeds) {
    double d;
    int k = seeds.length;
    for (int i = 0; i < data.length; i++) data[i].c = nearest (data[i], seeds, k, out d);
    while (true) {
        int[] len;
        var mean = centroids (k, data, out len);
        int changes = 0;
        for (int i = 0; i < data.length; i++) {
            int c_min = nearest (data[i], mean, k, out d);
            if (c_min != data[i].c) {
                changes++;
                data[i].c = c_min;
            }
        }
        if (changes == 0) return;
    }
}

void kmpp (int k, Point[] data) {
    k_means (data, kmpp_seeds (k, data));
}

struct ECParam {
    int k;
    int n_points;
    int x_box;
    int y_box;
    int stdv;
}

// k origin points are picked in a box; the data are normally distributed around them.
Point[] gen_ec_data (ECParam ec, out Mean[] orig) {
    orig = new Mean[ec.k];
    var data = new Point[ec.n_points];
    int n = 0;
    for (int i = 0; i < ec.k; i++) {
        orig[i].x = rand_float () * ec.x_box;
        orig[i].y = rand_float () * ec.y_box;
        for (int j = ec.n_points / ec.k; j > 0; j--) {
            data[n].x = to_grid (gauss (orig[i].x, ec.stdv));
            data[n].y = to_grid (gauss (orig[i].y, ec.stdv));
            data[n].c = i;
            n++;
        }
    }
    return data;
}

void vis (ECParam ec, Point[] data, string fn) {
    var colors = new int[ec.k, 3];
    for (int i = 0; i < ec.k; i++) {
        for (int j = 0; j < 3; j++) colors[i, j] = rand_int (10);
    }
    int width = ec.x_box + 2 * ec.stdv;
    int height = ec.y_box + 2 * ec.stdv;
    var im = new int[width * height, 3];
    for (int i = 0; i < width * height; i++) {
        for (int j = 0; j < 3; j++) im[i, j] = 9;
    }
    foreach (var p in data) {
        int imx = (int) Math.floor (p.x) + ec.stdv;
        int imy = (int) Math.floor (ec.y_box - p.y) + ec.stdv;
        if (imx >= 0 && imx < width && imy >= 0 && imy < height) {
            for (int j = 0; j < 3; j++) im[imy * width + imx, j] = colors[p.c, j];
        }
    }
    var f = FileStream.open (fn, "wb");
    if (f == null) error ("cannot write %s", fn);
    f.printf ("P3\n%d %d\n9\n", width, height);
    int checksum = 0;
    for (int i = 0; i < width * height; i++) {
        f.printf ("%d %d %d%c", im[i, 0], im[i, 1], im[i, 2], (i + 1) % width == 0 ? '\n' : ' ');
        for (int j = 0; j < 3; j++) checksum = (checksum * 31 + im[i, j]) % 1000003;
    }
    print ("Wrote %s: %dx%d, checksum %d\n", fn, width, height, checksum);
}

void main () {
    ECParam ec = { 6, 30000, 300, 200, 30 };

    Mean[] origin;
    var data = gen_ec_data (ec, out origin);
    vis (ec, data, "origin.ppm");
    print ("\nData set origins:\n    x      y\n");
    foreach (var o in origin) print ("%5.1f  %5.1f\n", o.x, o.y);

    kmpp (ec.k, data);

    print ("\nCluster centroids, mean distance from centroid, number of points:\n");
    print ("    x      y  distance  points\n");
    int[] len;
    var cent = centroids (ec.k, data, out len);
    var dist = new double[ec.k];
    foreach (var p in data) dist[p.c] += Math.hypot (p.x - cent[p.c].x, p.y - cent[p.c].y);
    for (int i = 0; i < ec.k; i++) {
        double mean = len[i] == 0 ? 0 : dist[i] / len[i];
        print ("%5.1f  %5.1f  %8.1f  %6d\n", cent[i].x, cent[i].y, mean, len[i]);
    }
    print ("\n");
    vis (ec, data, "clusters.ppm");
}
