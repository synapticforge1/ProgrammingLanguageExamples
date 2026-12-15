// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    static int findNth(String s, char c, int n) {
        if (n == 1) return s.indexOf(c);
        return s.indexOf(c, findNth(s, c, n - 1) + 1);
    }

    static String selectiveReplace(String s, Set... ops) {
        char[] chars = s.toCharArray();
        for (Set set : ops)
            chars[findNth(s, set.old, set.n)] = set.rep;
        return new String(chars);
    }

    record Set(int n, char old, char rep) { }

    public static void main(String[] args) {
        String input = "abracadabra";
        String result = selectiveReplace(input,
            new Set(1, 'a', 'A'),
            new Set(2, 'a', 'B'),
            new Set(4, 'a', 'C'),
            new Set(5, 'a', 'D'),
            new Set(1, 'b', 'E'),
            new Set(2, 'r', 'F'));
        System.out.println(input + " -> " + result);
    }
}
