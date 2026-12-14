// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
static void InsertAfter<T>(LinkedListNode<T> prev, T value)
{
    prev.Next = new LinkedListNode<T>(value, prev.Next);
}

static void Show(LinkedListNode<char>? p)
{
    var parts = new System.Collections.Generic.List<string>();
    for (; p != null; p = p.Next)
        parts.Add(p.Value.ToString());
    System.Console.WriteLine(string.Join(" -> ", parts));
}

//Create A->B
var A = new LinkedListNode<char>('A');
InsertAfter(A, 'B');
Show(A);
//Insert C between A and B
InsertAfter(A, 'C');
Show(A);
//Insert D after B, at the end
InsertAfter(A.Next!.Next!, 'D');
Show(A);

class LinkedListNode<T>
{
    public T Value { get; set; }
    public LinkedListNode<T>? Next { get; set; }

    public LinkedListNode(T value, LinkedListNode<T>? next = null)
    {
        Value = value;
        Next = next;
    }
}
