using System;

class Program
{
    static void Centroid(double[][] pts)
    {
        int n = pts.Length;
        int d = pts[0].Length;
        double[] ctr = new double[d];
        for (int j = 0; j < d; ++j)
        {
            ctr[j] = 0.0;
            for (int i = 0; i < n; ++i)
            {
                ctr[j] += pts[i][j];
            }
            ctr[j] /= n;
        }
        Console.Write("{");
        for (int i = 0; i < n; ++i)
        {
            Console.Write("{");
            for (int j = 0; j < d; ++j)
            {
                Console.Write(pts[i][j]);
                if (j < d - 1) Console.Write(", ");
            }
            Console.Write("}");
            if (i < n - 1) Console.Write(", ");
        }
        Console.Write("} => Centroid: {");
        for (int j = 0; j < d; ++j)
        {
            Console.Write(ctr[j]);
            if (j < d - 1) Console.Write(", ");
        }
        Console.WriteLine("}");
    }

    static void Main()
    {
        double[][] pts1 = { new double[] { 1 }, new double[] { 2 }, new double[] { 3 } };
        double[][] pts2 = { new double[] { 8, 2 }, new double[] { 0, 0 } };
        double[][] pts3 = { new double[] { 5, 5, 0 }, new double[] { 10, 10, 0 } };
        double[][] pts4 = { new double[] { 1, 3.1, 6.5 }, new double[] { -2, -5, 3.4 }, new double[] { -7, -4, 9 }, new double[] { 2, 0, 3 } };
        double[][] pts5 = { new double[] { 0, 0, 0, 0, 1 }, new double[] { 0, 0, 0, 1, 0 }, new double[] { 0, 0, 1, 0, 0 }, new double[] { 0, 1, 0, 0, 0 } };
        Centroid(pts1);
        Centroid(pts2);
        Centroid(pts3);
        Centroid(pts4);
        Centroid(pts5);
    }
}