// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.LinkedList;

public class Main {
    public static void main(String[] args) {
        LinkedList<String> list = new LinkedList<String>();
        list.add("big");
        list.add("fjords");
        list.add("vex");
        list.add("quick");
        list.add("waltz");
        list.add("nymph");

        StringBuilder sb = new StringBuilder();
        for (String i : list) {
            if (sb.length() > 0) sb.append(" -> ");
            sb.append(i);
        }
        System.out.println(sb);
    }
}
