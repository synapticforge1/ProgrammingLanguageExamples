// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.*;

public class Main {

    static class Node<T> {
        T value;
        Node<T> left;
        Node<T> right;

        Node(T value) {
            this.value = value;
        }

        void visit() {
            System.out.print(this.value + " ");
        }
    }

    static enum ORDER {
        PREORDER, INORDER, POSTORDER, REVERSE_PREORDER, LEVEL, BOTTOM_UP
    }

    static <T> void traverse(Node<T> node, ORDER order) {
        if (node == null) {
            return;
        }
        switch (order) {
        case PREORDER:
            node.visit();
            traverse(node.left, order);
            traverse(node.right, order);
            break;
        case INORDER:
            traverse(node.left, order);
            node.visit();
            traverse(node.right, order);
            break;
        case POSTORDER:
            traverse(node.left, order);
            traverse(node.right, order);
            node.visit();
            break;
        case REVERSE_PREORDER:
            traverse(node.right, order);
            traverse(node.left, order);
            node.visit();
            break;
        case LEVEL:
        case BOTTOM_UP:
            Queue<Node<T>> queue = new LinkedList<>();
            List<Node<T>> seen = new ArrayList<>();
            queue.add(node);
            while (!queue.isEmpty()) {
                Node<T> next = queue.remove();
                seen.add(next);
                if (next.left != null)
                    queue.add(next.left);
                if (next.right != null)
                    queue.add(next.right);
            }
            if (order == ORDER.BOTTOM_UP)
                Collections.reverse(seen);
            for (Node<T> n : seen)
                n.visit();
        }
    }

    public static void main(String[] args) {

        Node<Integer> one = new Node<Integer>(1);
        Node<Integer> two = new Node<Integer>(2);
        Node<Integer> three = new Node<Integer>(3);
        Node<Integer> four = new Node<Integer>(4);
        Node<Integer> five = new Node<Integer>(5);
        Node<Integer> six = new Node<Integer>(6);
        Node<Integer> seven = new Node<Integer>(7);
        Node<Integer> eight = new Node<Integer>(8);
        Node<Integer> nine = new Node<Integer>(9);

        one.left = two;
        one.right = three;
        two.left = four;
        two.right = five;
        three.left = six;
        four.left = seven;
        six.left = eight;
        six.right = nine;

        System.out.print("  preorder: ");
        traverse(one, ORDER.PREORDER);
        System.out.println();
        System.out.print("   inorder: ");
        traverse(one, ORDER.INORDER);
        System.out.println();
        System.out.print(" postorder: ");
        traverse(one, ORDER.POSTORDER);
        System.out.println();
        System.out.print("levelorder: ");
        traverse(one, ORDER.LEVEL);
        System.out.println();

        System.out.println("\nThe generalisation of function dfs allows:");
        System.out.print("    reverse_preorder: ");
        traverse(one, ORDER.REVERSE_PREORDER);
        System.out.println();
        System.out.println("The generalisation of function ls allows:");
        System.out.print("     bottom_up_order: ");
        traverse(one, ORDER.BOTTOM_UP);
        System.out.println();
    }
}
