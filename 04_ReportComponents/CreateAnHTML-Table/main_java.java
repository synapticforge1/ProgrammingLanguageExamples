// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    // The random numbers (random.nextInt) are replaced by one fixed table.
    static final int[][] DATA = {
        {4821, 7305, 1962}, {9140, 2577, 6038}, {3316, 8891, 5724},
        {7059, 1483, 9276}, {2648, 6512, 3897}
    };

    static String generateHTMLTable() {
        StringBuilder string = new StringBuilder();
        string.append("<table>\n");
        string.append("<tr><th></th><th>X</th><th>Y</th><th>Z</th></tr>\n");
        for (int countA = 0; countA < 5; countA++) {
            string.append("<tr><td style=\"font-weight: bold;\">%d</td>".formatted(countA + 1));
            for (int countB = 0; countB < 3; countB++) {
                string.append("<td>%d</td>".formatted(DATA[countA][countB]));
            }
            string.append("</tr>\n");
        }
        string.append("</table>");
        return string.toString();
    }

    public static void main(String[] args) {
        System.out.println(generateHTMLTable());
    }
}
