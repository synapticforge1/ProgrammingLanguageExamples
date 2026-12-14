// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
static void Show(LinkedListNode<int>? p)
{
    var parts = new System.Collections.Generic.List<string>();
    for (; p != null; p = p.Next)
        parts.Add(p.Value.ToString());
    System.Console.WriteLine(string.Join(" -> ", parts));
}

var head = new LinkedListNode<int>(1, new LinkedListNode<int>(2, new LinkedListNode<int>(3)));
Show(head);
head.Next!.Value = 20;          // the data member is mutable
Show(head);
head.Next = head.Next.Next;     // so is the link: unlink the middle element
Show(head);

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
