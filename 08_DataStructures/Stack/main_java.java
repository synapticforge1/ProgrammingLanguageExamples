// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added for the shared test data. See ATTRIBUTION.md.
public class Main {
    static class Stack<T> {
        private Node first = null;
        public boolean isEmpty(){
            return first == null;
        }
        public T Pop(){
            if(isEmpty())
                throw new RuntimeException("Can't Pop from an empty Stack.");
            else{
                T temp = first.value;
                first = first.next;
                return temp;
            }
        }
        public void Push(T o){
            first = new Node(o, first);
        }
        class Node{
            public Node next;
            public T value;
            public Node(T value){
                this(value, null);
            }
            public Node(T value, Node next){
                this.next = next;
                this.value = value;
            }
        }
    }

    public static void main(String[] args) {
        Stack<Integer> s = new Stack<>();
        System.out.println("empty: " + s.isEmpty());
        for (int i = 1; i <= 3; i++) {
            s.Push(i);
            System.out.println("push " + i);
        }
        System.out.println("empty: " + s.isEmpty());
        while (!s.isEmpty()) {
            System.out.println("pop " + s.Pop());
        }
        System.out.println("empty: " + s.isEmpty());
    }
}
