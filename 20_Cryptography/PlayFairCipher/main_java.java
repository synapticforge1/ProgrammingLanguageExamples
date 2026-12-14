// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.awt.Point;

public class Main {
    private static char[][] charTable;
    private static Point[] positions;

    public static void main(String[] args) {
        // Fixed input (the task's example) instead of reading it from the terminal.
        String key = "Playfair example";
        String txt = "Hide the gold in...the TREESTUMP!!!";
        boolean changeJtoI = true;

        createTable(key, changeJtoI);

        System.out.println("The table to be used is :\n");
        for (char[] row : charTable) {
            StringBuilder line = new StringBuilder();
            for (int j = 0; j < 5; j++) {
                if (j > 0) line.append(' ');
                line.append(row[j]);
            }
            System.out.println(line);
        }

        String enc = encode(prepareText(txt, changeJtoI));

        System.out.printf("%nEncoded text is : %s%n", digrams(enc));
        System.out.printf("Decoded text is : %s%n", digrams(decode(enc)));
    }

    // Digrams separated by spaces.
    private static String digrams(String s) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < s.length(); i += 2) {
            if (i > 0) sb.append(' ');
            sb.append(s, i, i + 2);
        }
        return sb.toString();
    }

    private static String prepareText(String s, boolean changeJtoI) {
        s = s.toUpperCase().replaceAll("[^A-Z]", "");
        return changeJtoI ? s.replace("J", "I") : s.replace("Q", "");
    }

    private static void createTable(String key, boolean changeJtoI) {
        charTable = new char[5][5];
        positions = new Point[26];

        String s = prepareText(key + "ABCDEFGHIJKLMNOPQRSTUVWXYZ", changeJtoI);

        int len = s.length();
        for (int i = 0, k = 0; i < len; i++) {
            char c = s.charAt(i);
            if (positions[c - 'A'] == null) {
                charTable[k / 5][k % 5] = c;
                positions[c - 'A'] = new Point(k % 5, k / 5);
                k++;
            }
        }
    }

    private static String encode(String s) {
        StringBuilder sb = new StringBuilder(s);

        for (int i = 0; i < sb.length(); i += 2) {

            if (i == sb.length() - 1)
                sb.append(sb.length() % 2 == 1 ? 'X' : "");

            else if (sb.charAt(i) == sb.charAt(i + 1))
                sb.insert(i + 1, 'X');
        }
        return codec(sb, 1);
    }

    private static String decode(String s) {
        return codec(new StringBuilder(s), 4);
    }

    private static String codec(StringBuilder text, int direction) {
        int len = text.length();
        for (int i = 0; i < len; i += 2) {
            char a = text.charAt(i);
            char b = text.charAt(i + 1);

            int row1 = positions[a - 'A'].y;
            int row2 = positions[b - 'A'].y;
            int col1 = positions[a - 'A'].x;
            int col2 = positions[b - 'A'].x;

            if (row1 == row2) {
                col1 = (col1 + direction) % 5;
                col2 = (col2 + direction) % 5;

            } else if (col1 == col2) {
                row1 = (row1 + direction) % 5;
                row2 = (row2 + direction) % 5;

            } else {
                int tmp = col1;
                col1 = col2;
                col2 = tmp;
            }

            text.setCharAt(i, charTable[row1][col1]);
            text.setCharAt(i + 1, charTable[row2][col2]);
        }
        return text.toString();
    }
}
