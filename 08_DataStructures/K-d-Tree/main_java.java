// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The three RC classes (KdTree, QuickSelect, the test class) are nested in Main for the single-file launch. The tree is
// built as in the RC solution (quickselect, with a middle pivot instead of a random one). The search is Moore's table 6.4,
// as in main_py.py, so that the visited-node count is the same in every language (the RC search counts nodes differently).
import java.util.*;

public class Main {
    static class KdTree {
        private int dimensions_;
        private Node root_ = null;

        public KdTree(int dimensions, List<Node> nodes) {
            dimensions_ = dimensions;
            root_ = makeTree(nodes, 0, nodes.size(), 0);
        }

        // Result of a search: nearest node, its squared distance and the number of nodes visited.
        public static class Result {
            Node nearest;
            double distSqd;
            int nodesVisited;
            Result(Node nearest, double distSqd, int nodesVisited) {
                this.nearest = nearest;
                this.distSqd = distSqd;
                this.nodesVisited = nodesVisited;
            }
        }

        public Result findNearest(Node target) {
            if (root_ == null)
                throw new IllegalStateException("Tree is empty!");
            return nn(root_, target, Double.POSITIVE_INFINITY);
        }

        // Moore's table 6.4, with a count of the nodes visited.
        private Result nn(Node kd, Node target, double maxDistSqd) {
            if (kd == null)
                return new Result(null, Double.POSITIVE_INFINITY, 0);
            int nodesVisited = 1;
            int s = kd.split_;
            boolean targetInLeft = target.get(s) <= kd.get(s);
            Node nearerKd = targetInLeft ? kd.left_ : kd.right_;
            Node furtherKd = targetInLeft ? kd.right_ : kd.left_;
            Result r = nn(nearerKd, target, maxDistSqd);
            Node nearest = r.nearest;
            double distSqd = r.distSqd;
            nodesVisited += r.nodesVisited;

            double maxDist = distSqd < maxDistSqd ? distSqd : maxDistSqd;
            double d = kd.get(s) - target.get(s);
            d *= d;
            if (d > maxDist)
                return new Result(nearest, distSqd, nodesVisited);
            d = kd.distance(target);
            if (d < distSqd) {
                nearest = kd;
                distSqd = d;
                maxDist = distSqd;
            }
            Result t = nn(furtherKd, target, maxDist);
            nodesVisited += t.nodesVisited;
            if (t.distSqd < distSqd) {
                nearest = t.nearest;
                distSqd = t.distSqd;
            }
            return new Result(nearest, distSqd, nodesVisited);
        }

        private Node makeTree(List<Node> nodes, int begin, int end, int index) {
            if (end <= begin)
                return null;
            int n = begin + (end - begin)/2;
            Node node = QuickSelect.select(nodes, begin, end - 1, n, new NodeComparator(index));
            node.split_ = index;
            index = (index + 1) % dimensions_;
            node.left_ = makeTree(nodes, begin, n, index);
            node.right_ = makeTree(nodes, n + 1, end, index);
            return node;
        }

        private static class NodeComparator implements Comparator<Node> {
            private int index_;

            private NodeComparator(int index) {
                index_ = index;
            }
            public int compare(Node n1, Node n2) {
                return Double.compare(n1.get(index_), n2.get(index_));
            }
        }

        public static class Node {
            private double[] coords_;
            private int split_ = 0;
            private Node left_ = null;
            private Node right_ = null;

            public Node(double[] coords) {
                coords_ = coords;
            }
            public Node(double x, double y) {
                this(new double[]{x, y});
            }
            public Node(double x, double y, double z) {
                this(new double[]{x, y, z});
            }
            double get(int index) {
                return coords_[index];
            }
            double distance(Node node) {
                double dist = 0;
                for (int i = 0; i < coords_.length; ++i) {
                    double d = coords_[i] - node.coords_[i];
                    dist += d * d;
                }
                return dist;
            }
            public String toString() {
                StringBuilder s = new StringBuilder("[");
                for (int i = 0; i < coords_.length; ++i) {
                    if (i > 0)
                        s.append(", ");
                    s.append(String.format(Locale.ROOT, "%.6f", coords_[i]));
                }
                s.append(']');
                return s.toString();
            }
        }
    }

    //
    // Java implementation of quickselect algorithm.
    // See https://en.wikipedia.org/wiki/Quickselect
    //
    static class QuickSelect {
        public static <T> T select(List<T> list, int left, int right, int n, Comparator<? super T> cmp) {
            for (;;) {
                if (left == right)
                    return list.get(left);
                int pivot = pivotIndex(left, right);
                pivot = partition(list, left, right, pivot, cmp);
                if (n == pivot)
                    return list.get(n);
                else if (n < pivot)
                    right = pivot - 1;
                else
                    left = pivot + 1;
            }
        }

        private static <T> int partition(List<T> list, int left, int right, int pivot, Comparator<? super T> cmp) {
            T pivotValue = list.get(pivot);
            swap(list, pivot, right);
            int store = left;
            for (int i = left; i < right; ++i) {
                if (cmp.compare(list.get(i), pivotValue) < 0) {
                    swap(list, store, i);
                    ++store;
                }
            }
            swap(list, right, store);
            return store;
        }

        private static <T> void swap(List<T> list, int i, int j) {
            T value = list.get(i);
            list.set(i, list.get(j));
            list.set(j, value);
        }

        // A middle pivot replaces the RC solution's random one, so runs are repeatable.
        private static int pivotIndex(int left, int right) {
            return left + (right - left) / 2;
        }
    }

    // minstd generator (start 1), so every language gets the same points
    private static long state = 1;

    private static double randomValue() {
        state = state * 48271 % 2147483647;
        return state / 2147483647.0;
    }

    private static void show(String heading, KdTree tree, KdTree.Node target) {
        KdTree.Result r = tree.findNearest(target);
        System.out.println(heading + ":");
        System.out.println("Point:            " + target);
        System.out.println("Nearest neighbor: " + r.nearest);
        System.out.println("Distance:         " + String.format(Locale.ROOT, "%.6f", Math.sqrt(r.distSqd)));
        System.out.println("Nodes visited:    " + r.nodesVisited);
        System.out.println();
    }

    private static void testWikipedia() {
        double[][] coords = {
            { 2, 3 }, { 5, 4 }, { 9, 6 }, { 4, 7 }, { 8, 1 }, { 7, 2 }
        };
        List<KdTree.Node> nodes = new ArrayList<>();
        for (int i = 0; i < coords.length; ++i)
            nodes.add(new KdTree.Node(coords[i]));
        KdTree tree = new KdTree(2, nodes);
        show("Wikipedia example data", tree, new KdTree.Node(9, 2));
    }

    private static KdTree.Node randomPoint() {
        double x = randomValue();
        double y = randomValue();
        double z = randomValue();
        return new KdTree.Node(x, y, z);
    }

    private static void testRandom(int points) {
        List<KdTree.Node> nodes = new ArrayList<>();
        for (int i = 0; i < points; ++i)
            nodes.add(randomPoint());
        KdTree tree = new KdTree(3, nodes);
        show("k-d tree with " + points + " random 3D points", tree, randomPoint());
    }

    public static void main(String[] args) {
        testWikipedia();
        testRandom(1000);
    }
}
