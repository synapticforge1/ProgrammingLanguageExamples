// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Transliterated from main_go.go (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
using System.Globalization;
using System.Text;

CultureInfo.CurrentCulture = CultureInfo.InvariantCulture;
var ec = new ECParam(6, 30000, 300, 200, 30);

var (origin, data) = KMeans.GenECData(ec);
KMeans.Vis(ec, data, "origin.ppm");
Console.Write("\nData set origins:\n    x      y\n");
foreach (var o in origin) Console.Write($"{o.X,5:F1}  {o.Y,5:F1}\n");

KMeans.Kmpp(ec.K, data);

Console.Write("\nCluster centroids, mean distance from centroid, number of points:\n");
Console.Write("    x      y  distance  points\n");
var (cent, len) = KMeans.Centroids(ec.K, data);
var dist = new double[ec.K];
foreach (var p in data) dist[p.C] += double.Hypot(p.P.X - cent[p.C].X, p.P.Y - cent[p.C].Y);
for (int i = 0; i < ec.K; i++)
{
    double mean = len[i] == 0 ? 0 : dist[i] / len[i];
    Console.Write($"{cent[i].X,5:F1}  {cent[i].Y,5:F1}  {mean,8:F1}  {len[i],6}\n");
}
Console.Write("\n");
KMeans.Vis(ec, data, "clusters.ppm");

record ECParam(int K, int NPoints, int XBox, int YBox, int Stdv);

record struct R2(double X, double Y);

record struct R2C(R2 P, int C); // C: cluster number

static class Minstd
{
    static long state = 1;

    public static long Next() => state = state * 48271 % 2147483647;

    public static double Float() => Next() / 2147483647.0;

    public static int Int(int n) => (int)(Next() % n);

    public static double Gauss(double mean, int stdv)
    {
        long total = 0;
        for (int i = 0; i < 12; i++) total += Next();
        return mean + stdv * (total / 2147483647.0 - 6);
    }
}

static class KMeans
{
    static double ToGrid(double v) => Math.Floor(v * 16 + 0.5) / 16;

    public static void Kmpp(int k, R2C[] data) => Lloyd(data, KmppSeeds(k, data));

    /// <summary>The ++ part: generates the initial means for the k-means algorithm.</summary>
    static R2[] KmppSeeds(int k, R2C[] data)
    {
        var s = new R2[k];
        s[0] = data[Minstd.Int(data.Length)].P;
        var d2 = new double[data.Length];
        for (int i = 1; i < k; i++)
        {
            double sum = 0;
            for (int n = 0; n < data.Length; n++)
            {
                var (_, dMin) = Nearest(data[n].P, s.AsSpan(0, i));
                d2[n] = dMin * dMin;
                sum += d2[n];
            }
            double target = Minstd.Float() * sum;
            int j = 0;
            for (sum = d2[0]; sum < target; sum += d2[j]) j++;
            s[i] = data[j].P;
        }
        return s;
    }

    /// <summary>The index of the nearest mean to a given point, and the distance to it.</summary>
    static (int, double) Nearest(R2 p, ReadOnlySpan<R2> mean)
    {
        int iMin = 0;
        double dMin = double.Hypot(p.X - mean[0].X, p.Y - mean[0].Y);
        for (int i = 1; i < mean.Length; i++)
        {
            double d = double.Hypot(p.X - mean[i].X, p.Y - mean[i].Y);
            if (d < dMin) (iMin, dMin) = (i, d);
        }
        return (iMin, dMin);
    }

    /// <summary>The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.</summary>
    public static (R2[], int[]) Centroids(int k, R2C[] data)
    {
        var mean = new R2[k];
        var len = new int[k];
        foreach (var p in data)
        {
            mean[p.C].X += p.P.X;
            mean[p.C].Y += p.P.Y;
            len[p.C]++;
        }
        for (int i = 0; i < k; i++)
        {
            if (len[i] == 0) continue;
            mean[i].X /= len[i];
            mean[i].Y /= len[i];
        }
        return (mean, len);
    }

    static void Lloyd(R2C[] data, R2[] mean)
    {
        for (int i = 0; i < data.Length; i++) data[i].C = Nearest(data[i].P, mean).Item1;
        int changes;
        do
        {
            (mean, _) = Centroids(mean.Length, data);
            changes = 0;
            for (int i = 0; i < data.Length; i++)
            {
                int cMin = Nearest(data[i].P, mean).Item1;
                if (cMin != data[i].C)
                {
                    changes++;
                    data[i].C = cMin;
                }
            }
        } while (changes > 0);
    }

    /// <summary>k origin points are picked in a box; the data are normally distributed around them.</summary>
    public static (R2[], R2C[]) GenECData(ECParam ec)
    {
        var orig = new R2[ec.K];
        var data = new R2C[ec.NPoints];
        for (int i = 0, n = 0; i < ec.K; i++)
        {
            double x = Minstd.Float() * ec.XBox;
            double y = Minstd.Float() * ec.YBox;
            orig[i] = new R2(x, y);
            for (int j = ec.NPoints / ec.K; j > 0; j--)
            {
                double px = ToGrid(Minstd.Gauss(x, ec.Stdv));
                double py = ToGrid(Minstd.Gauss(y, ec.Stdv));
                data[n++] = new R2C(new R2(px, py), i);
            }
        }
        return (orig, data);
    }

    public static void Vis(ECParam ec, R2C[] data, string fn)
    {
        var colors = new int[ec.K][];
        for (int i = 0; i < ec.K; i++) colors[i] = [Minstd.Int(10), Minstd.Int(10), Minstd.Int(10)];
        int width = ec.XBox + 2 * ec.Stdv;
        int height = ec.YBox + 2 * ec.Stdv;
        var im = new int[width * height][];
        Array.Fill(im, [9, 9, 9]);
        foreach (var p in data)
        {
            int imx = (int)Math.Floor(p.P.X) + ec.Stdv;
            int imy = (int)Math.Floor(ec.YBox - p.P.Y) + ec.Stdv;
            if (imx >= 0 && imx < width && imy >= 0 && imy < height) im[imy * width + imx] = colors[p.C];
        }
        var text = new StringBuilder($"P3\n{width} {height}\n9\n");
        int checksum = 0;
        for (int i = 0; i < im.Length; i++)
        {
            text.Append(string.Join(' ', im[i])).Append((i + 1) % width == 0 ? '\n' : ' ');
            foreach (int v in im[i]) checksum = (checksum * 31 + v) % 1000003;
        }
        File.WriteAllText(fn, text.ToString());
        Console.Write($"Wrote {fn}: {width}x{height}, checksum {checksum}\n");
    }
}
