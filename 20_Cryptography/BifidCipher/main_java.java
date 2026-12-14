// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.awt.Point;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Main {

    public static void main(String[] args) {
        final String text = "The invasion will start on the first of January";
        final Bifid typical = new Bifid(5, "ABCDEFGHIKLMNOPQRSTUVWXYZ");
        final Bifid example = new Bifid(5, "BGWKZQPNDSIOAXEFCLUMTHYVR");
        final Bifid playfire = new Bifid(5, "PLAYFIREXMBCDGHKNOQSTUVWZ");
        final Bifid alnum = new Bifid(6, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789");

        runTest(typical, "ATTACKATDAWN");
        runTest(example, "FLEEATONCE");
        runTest(typical, "FLEEATONCE");
        runTest(playfire, text.toUpperCase().replace("J", "I"));
        runTest(alnum, text.toUpperCase());
    }

    private static void runTest(Bifid bifid, String message) {
        bifid.display();
        System.out.println("Message  : " + message);
        String encrypted = bifid.encrypt(message);
        System.out.println("Encrypted: " + encrypted);
        String decrypted = bifid.decrypt(encrypted);
        System.out.println("Decrypted: " + decrypted);
        System.out.println();
    }
}

final class Bifid {

    public Bifid(int aN, String aText) {
        if (aText.length() != aN * aN) {
            throw new IllegalArgumentException("Incorrect length of text");
        }

        grid = new char[aN][aN];
        n = aN;

        int row = 0;
        int col = 0;
        for (char ch : aText.toCharArray()) {
            grid[row][col] = ch;
            coordinates.put(ch, new Point(row, col));
            col += 1;
            if (col == aN) {
                col = 0;
                row += 1;
            }
        }

        if (aN == 5) {
            coordinates.put('J', coordinates.get('I'));
        }
    }

    // Letters that are not in the square (spaces) are ignored.
    public String encrypt(String aText) {
        List<Integer> rowOne = new ArrayList<Integer>();
        List<Integer> rowTwo = new ArrayList<Integer>();

        for (char ch : aText.toCharArray()) {
            Point coordinate = coordinates.get(ch);
            if (coordinate != null) {
                rowOne.add(coordinate.x);
                rowTwo.add(coordinate.y);
            }
        }

        rowOne.addAll(rowTwo);
        StringBuilder result = new StringBuilder();
        for (int i = 0; i < rowOne.size() - 1; i += 2) {
            result.append(grid[rowOne.get(i)][rowOne.get(i + 1)]);
        }
        return result.toString();
    }

    public String decrypt(String aText) {
        List<Integer> row = new ArrayList<Integer>();
        for (char ch : aText.toCharArray()) {
            Point coordinate = coordinates.get(ch);
            if (coordinate != null) {
                row.add(coordinate.x);
                row.add(coordinate.y);
            }
        }

        final int middle = row.size() / 2;
        List<Integer> rowOne = row.subList(0, middle);
        List<Integer> rowTwo = row.subList(middle, row.size());

        StringBuilder result = new StringBuilder();
        for (int i = 0; i < middle; i++) {
            result.append(grid[rowOne.get(i)][rowTwo.get(i)]);
        }
        return result.toString();
    }

    // Prints the square the way Python's pprint prints a tuple of tuples.
    public void display() {
        for (int r = 0; r < n; r++) {
            StringBuilder line = new StringBuilder(r == 0 ? "((" : " (");
            for (int c = 0; c < n; c++) {
                if (c > 0) {
                    line.append(", ");
                }
                line.append('\'').append(grid[r][c]).append('\'');
            }
            line.append(r == n - 1 ? "))" : "),");
            System.out.println(line);
        }
    }

    private char[][] grid;
    private int n;
    private Map<Character, Point> coordinates = new HashMap<Character, Point>();
}
