// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
var head = new Node<string>("big",
    new Node<string>("fjords",
        new Node<string>("vex",
            new Node<string>("quick", new Node<string>("waltz", new Node<string>("nymph"))))));

var parts = new System.Collections.Generic.List<string>();
var current = head;
while (current != null)
{
    parts.Add(current.Value);

    current = current.Next;
}
System.Console.WriteLine(string.Join(" -> ", parts));

class Node<T>
{
    public T Value { get; set; }
    public Node<T>? Next { get; set; }

    public Node(T value, Node<T>? next = null)
    {
        Value = value;
        Next = next;
    }
}
