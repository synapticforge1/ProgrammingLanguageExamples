// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Weights are integer counts, and queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
using System;
using System.Collections.Generic;
using System.Linq;

const string Example = "this is an example for huffman encoding";

var huffman = new Huffman<char>(Example);
var chars = new HashSet<char>(Example);
var table = chars.Select(c => (Symbol: c, Weight: Example.Count(x => x == c), Code: string.Concat(huffman.Encode(c))))
    .OrderBy(t => t.Code.Length).ThenBy(t => t.Symbol).ToList();
Console.WriteLine("Symbol\tWeight\tHuffman Code");
foreach (var t in table)
{
    Console.WriteLine($"{t.Symbol}\t\t{t.Weight}\t\t{t.Code}");
}

public class PriorityQueue<T> where T : IComparable
{
    protected List<T> LstHeap = new List<T>();

    public virtual int Count
    {
        get { return LstHeap.Count; }
    }

    public virtual void Add(T val)
    {
        LstHeap.Add(val);
        SetAt(LstHeap.Count - 1, val);
        UpHeap(LstHeap.Count - 1);
    }

    public virtual T Peek()
    {
        if (LstHeap.Count == 0)
        {
            throw new IndexOutOfRangeException("Peeking at an empty priority queue");
        }
        return LstHeap[0];
    }

    public virtual T Pop()
    {
        if (LstHeap.Count == 0)
        {
            throw new IndexOutOfRangeException("Popping an empty priority queue");
        }
        T valRet = LstHeap[0];

        SetAt(0, LstHeap[LstHeap.Count - 1]);
        LstHeap.RemoveAt(LstHeap.Count - 1);
        DownHeap(0);
        return valRet;
    }

    protected virtual void SetAt(int i, T val)
    {
        LstHeap[i] = val;
    }

    protected bool RightSonExists(int i)
    {
        return RightChildIndex(i) < LstHeap.Count;
    }

    protected bool LeftSonExists(int i)
    {
        return LeftChildIndex(i) < LstHeap.Count;
    }

    protected int ParentIndex(int i)
    {
        return (i - 1) / 2;
    }

    protected int LeftChildIndex(int i)
    {
        return 2 * i + 1;
    }

    protected int RightChildIndex(int i)
    {
        return 2 * (i + 1);
    }

    protected T ArrayVal(int i)
    {
        return LstHeap[i];
    }

    protected T Parent(int i)
    {
        return LstHeap[ParentIndex(i)];
    }

    protected T Left(int i)
    {
        return LstHeap[LeftChildIndex(i)];
    }

    protected T Right(int i)
    {
        return LstHeap[RightChildIndex(i)];
    }

    protected void Swap(int i, int j)
    {
        T valHold = ArrayVal(i);
        SetAt(i, LstHeap[j]);
        SetAt(j, valHold);
    }

    protected void UpHeap(int i)
    {
        while (i > 0 && ArrayVal(i).CompareTo(Parent(i)) > 0)
        {
            Swap(i, ParentIndex(i));
            i = ParentIndex(i);
        }
    }

    protected void DownHeap(int i)
    {
        while (i >= 0)
        {
            int iContinue = -1;

            if (RightSonExists(i) && Right(i).CompareTo(ArrayVal(i)) > 0)
            {
                iContinue = Left(i).CompareTo(Right(i)) < 0 ? RightChildIndex(i) : LeftChildIndex(i);
            }
            else if (LeftSonExists(i) && Left(i).CompareTo(ArrayVal(i)) > 0)
            {
                iContinue = LeftChildIndex(i);
            }

            if (iContinue >= 0 && iContinue < LstHeap.Count)
            {
                Swap(i, iContinue);
            }
            i = iContinue;
        }
    }
}

internal class HuffmanNode<T> : IComparable where T : IComparable
{
    internal HuffmanNode(int weight, T value)
    {
        Weight = weight;
        LeftSon = RightSon = Parent = null;
        Value = value;
        Key = value;
        IsLeaf = true;
    }

    internal HuffmanNode(HuffmanNode<T> leftSon, HuffmanNode<T> rightSon)
    {
        LeftSon = leftSon;
        RightSon = rightSon;
        Weight = leftSon.Weight + rightSon.Weight;
        Key = leftSon.Key;
        leftSon.IsZero = true;
        rightSon.IsZero = false;
        leftSon.Parent = rightSon.Parent = this;
        IsLeaf = false;
    }

    internal HuffmanNode<T> LeftSon { get; set; }
    internal HuffmanNode<T> RightSon { get; set; }
    internal HuffmanNode<T> Parent { get; set; }
    internal T Value { get; set; }
    internal T Key { get; set; } // first symbol of the subtree: the tie-break
    internal bool IsLeaf { get; set; }

    internal bool IsZero { get; set; }

    internal int Bit
    {
        get { return IsZero ? 0 : 1; }
    }

    internal bool IsRoot
    {
        get { return Parent == null; }
    }

    internal int Weight { get; set; }

    // the queue is a max-heap, so the lightest node (then the lowest symbol) compares greatest
    public int CompareTo(object obj)
    {
        var other = (HuffmanNode<T>)obj;
        int c = Weight.CompareTo(other.Weight);
        if (c == 0) c = Key.CompareTo(other.Key);
        return -c;
    }
}

public class Huffman<T> where T : IComparable
{
    private readonly Dictionary<T, HuffmanNode<T>> _leafDictionary = new Dictionary<T, HuffmanNode<T>>();
    private readonly HuffmanNode<T> _root;

    public Huffman(IEnumerable<T> values)
    {
        var counts = new Dictionary<T, int>();
        var priorityQueue = new PriorityQueue<HuffmanNode<T>>();
        foreach (T value in values)
        {
            if (!counts.ContainsKey(value))
            {
                counts[value] = 0;
            }
            counts[value]++;
        }

        foreach (T value in counts.Keys)
        {
            var node = new HuffmanNode<T>(counts[value], value);
            priorityQueue.Add(node);
            _leafDictionary[value] = node;
        }

        while (priorityQueue.Count > 1)
        {
            HuffmanNode<T> leftSon = priorityQueue.Pop();
            HuffmanNode<T> rightSon = priorityQueue.Pop();
            var parent = new HuffmanNode<T>(leftSon, rightSon);
            priorityQueue.Add(parent);
        }
        _root = priorityQueue.Pop();
        _root.IsZero = false;
    }

    public List<int> Encode(T value)
    {
        var returnValue = new List<int>();
        Encode(value, returnValue);
        return returnValue;
    }

    public void Encode(T value, List<int> encoding)
    {
        if (!_leafDictionary.ContainsKey(value))
        {
            throw new ArgumentException("Invalid value in Encode");
        }
        HuffmanNode<T> nodeCur = _leafDictionary[value];
        var reverseEncoding = new List<int>();
        while (!nodeCur.IsRoot)
        {
            reverseEncoding.Add(nodeCur.Bit);
            nodeCur = nodeCur.Parent;
        }

        reverseEncoding.Reverse();
        encoding.AddRange(reverseEncoding);
    }
}
