// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The tree is built as in the RC solution (sort of each segment, median in the middle). The search is Moore's table 6.4,
// as in main_py.py, so that the visited-node count is the same in every language (the RC search counts nodes differently).
// The generic Point<TCoord> of the RC solution is a plain double point here.
using System;
using System.Globalization;
using System.Linq;
using System.Text;

static void TestWikipedia()
{
    Console.WriteLine("Wikipedia example data:");
    var points = new Point[] {
        new Point(2, 3), new Point(5, 4), new Point(9, 6),
        new Point(4, 7), new Point(8, 1), new Point(7, 2)
    };
    var tree = new KdTree(points);
    Show(tree, new Point(9, 2));
}

static void TestRandom(int count)
{
    Console.WriteLine($"k-d tree with {count} random 3D points:");
    var tree = new KdTree(Enumerable.Range(0, count).Select(_ => RandomPoint()));
    Show(tree, RandomPoint());
}

static Point RandomPoint()
{
    double x = Gen.Next();
    double y = Gen.Next();
    double z = Gen.Next();
    return new Point(x, y, z);
}

static void Show(KdTree tree, Point query)
{
    var (nearest, distSqd, visited) = tree.Nearest(query);
    Console.WriteLine($"Point:            {query}");
    Console.WriteLine($"Nearest neighbor: {nearest}");
    Console.WriteLine($"Distance:         {Math.Sqrt(distSqd).ToString("F6", CultureInfo.InvariantCulture)}");
    Console.WriteLine($"Nodes visited:    {visited}");
    Console.WriteLine();
}

TestWikipedia();
TestRandom(1000);

// minstd generator (start 1), so every language gets the same points
public static class Gen
{
    private static long state = 1;

    public static double Next()
    {
        state = state * 48271 % 2147483647;
        return state / 2147483647.0;
    }
}

/// <summary>A point in N-dimensional space.</summary>
public readonly struct Point
{
    private readonly double[] _coords;
    public int Dimensions => _coords.Length;

    public Point(params double[] coords)
    {
        _coords = (double[])coords.Clone();
    }

    public double Get(int index) => _coords[index];

    /// <summary>Squared Euclidean distance to another point.</summary>
    public double DistanceSquared(Point other)
    {
        double distSq = 0;
        for (int i = 0; i < Dimensions; ++i)
        {
            double d = Get(i) - other.Get(i);
            distSq += d * d;
        }
        return distSq;
    }

    public override string ToString()
    {
        var sb = new StringBuilder("[");
        for (int i = 0; i < Dimensions; ++i)
        {
            if (i > 0)
                sb.Append(", ");
            sb.Append(_coords[i].ToString("F6", CultureInfo.InvariantCulture));
        }
        return sb.Append(']').ToString();
    }
}

public class KdTree
{
    private class Node
    {
        public Point Point { get; }
        public int Split { get; set; }
        public Node Left { get; set; }
        public Node Right { get; set; }

        public Node(Point point)
        {
            Point = point;
        }

        public double Get(int index) => Point.Get(index);
    }

    private class NodeComparer : System.Collections.Generic.IComparer<Node>
    {
        private readonly int _dimensionIndex;

        public NodeComparer(int dimensionIndex)
        {
            _dimensionIndex = dimensionIndex;
        }

        public int Compare(Node x, Node y)
        {
            return x.Get(_dimensionIndex).CompareTo(y.Get(_dimensionIndex));
        }
    }

    private readonly Node[] _nodes;
    private readonly Node _root;
    private readonly int _dimensions;

    public KdTree(System.Collections.Generic.IEnumerable<Point> points)
    {
        _nodes = points.Select(p => new Node(p)).ToArray();
        _dimensions = _nodes[0].Point.Dimensions;
        _root = MakeTree(0, _nodes.Length, 0);
    }

    private Node MakeTree(int begin, int end, int index)
    {
        if (end <= begin)
            return null;

        // Sort the segment on the current dimension; the median is the middle element.
        Array.Sort(_nodes, begin, end - begin, new NodeComparer(index));
        int n = begin + (end - begin) / 2;
        while (n + 1 < end && _nodes[n + 1].Get(index) == _nodes[n].Get(index))
            n++;

        Node currentNode = _nodes[n];
        currentNode.Split = index;
        int nextIndex = (index + 1) % _dimensions;
        currentNode.Left = MakeTree(begin, n, nextIndex);
        currentNode.Right = MakeTree(n + 1, end, nextIndex);
        return currentNode;
    }

    public (Point nearest, double distSqd, int nodesVisited) Nearest(Point point)
    {
        return Nn(_root, point, double.PositiveInfinity);
    }

    // Moore's table 6.4, with a count of the nodes visited.
    private (Point nearest, double distSqd, int nodesVisited) Nn(Node kd, Point target, double maxDistSqd)
    {
        if (kd == null)
            return (default, double.PositiveInfinity, 0);

        int nodesVisited = 1;
        int s = kd.Split;
        Point pivot = kd.Point;
        bool targetInLeft = target.Get(s) <= pivot.Get(s);
        Node nearerKd = targetInLeft ? kd.Left : kd.Right;
        Node furtherKd = targetInLeft ? kd.Right : kd.Left;

        var (nearest, distSqd, nv) = Nn(nearerKd, target, maxDistSqd);
        nodesVisited += nv;

        double maxDist = distSqd < maxDistSqd ? distSqd : maxDistSqd;
        double d = pivot.Get(s) - target.Get(s);
        d *= d;
        if (d > maxDist)
            return (nearest, distSqd, nodesVisited);
        d = pivot.DistanceSquared(target);
        if (d < distSqd)
        {
            nearest = pivot;
            distSqd = d;
            maxDist = distSqd;
        }

        var (tempNearest, tempSqd, nv2) = Nn(furtherKd, target, maxDist);
        nodesVisited += nv2;
        if (tempSqd < distSqd)
        {
            nearest = tempNearest;
            distSqd = tempSqd;
        }
        return (nearest, distSqd, nodesVisited);
    }
}
