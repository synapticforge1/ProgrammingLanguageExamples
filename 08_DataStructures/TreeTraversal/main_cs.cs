// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

var tree = new Node(1, new Node(2, new Node(4, new Node(7)), new Node(5)), new Node(3, new Node(6, new Node(8), new Node(9))));
foreach (var (label, traversal) in new (string, Func<IEnumerable<int>>)[] {
    ("  preorder:", tree.Preorder), ("   inorder:", tree.Inorder),
    (" postorder:", tree.Postorder), ("levelorder:", tree.LevelOrder) })
    Console.WriteLine("{0} {1}", label, string.Join(" ", traversal()));
Console.WriteLine();
Console.WriteLine("The generalisation of function dfs allows:");
Console.WriteLine("    reverse_preorder: {0}", string.Join(" ", tree.ReversePreorder()));
Console.WriteLine("The generalisation of function ls allows:");
Console.WriteLine("     bottom_up_order: {0}", string.Join(" ", tree.BottomUpOrder()));

class Node
{
    int Value;
    Node Left;
    Node Right;

    public Node(int value = default(int), Node left = default(Node), Node right = default(Node))
    {
        Value = value;
        Left = left;
        Right = right;
    }

    public IEnumerable<int> Preorder()
    {
        yield return Value;
        if (Left != null)
            foreach (var value in Left.Preorder())
                yield return value;
        if (Right != null)
            foreach (var value in Right.Preorder())
                yield return value;
    }

    public IEnumerable<int> Inorder()
    {
        if (Left != null)
            foreach (var value in Left.Inorder())
                yield return value;
        yield return Value;
        if (Right != null)
            foreach (var value in Right.Inorder())
                yield return value;
    }

    public IEnumerable<int> Postorder()
    {
        if (Left != null)
            foreach (var value in Left.Postorder())
                yield return value;
        if (Right != null)
            foreach (var value in Right.Postorder())
                yield return value;
        yield return Value;
    }

    // right, left, node
    public IEnumerable<int> ReversePreorder()
    {
        if (Right != null)
            foreach (var value in Right.ReversePreorder())
                yield return value;
        if (Left != null)
            foreach (var value in Left.ReversePreorder())
                yield return value;
        yield return Value;
    }

    public IEnumerable<int> LevelOrder()
    {
        var queue = new Queue<Node>();
        queue.Enqueue(this);
        while (queue.Any())
        {
            var node = queue.Dequeue();
            yield return node.Value;
            if (node.Left != null)
                queue.Enqueue(node.Left);
            if (node.Right != null)
                queue.Enqueue(node.Right);
        }
    }

    // level order, read backwards
    public IEnumerable<int> BottomUpOrder()
    {
        return LevelOrder().Reverse();
    }
}
