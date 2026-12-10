// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
  import std.stdio;

  // The random numbers (uniform) are replaced by one fixed table.
  immutable int[3][5] data = [[4821, 7305, 1962], [9140, 2577, 6038], [3316, 8891, 5724],
                              [7059, 1483, 9276], [2648, 6512, 3897]];

  writeln("<table>");
  writeln("<tr><th></th><th>X</th><th>Y</th><th>Z</th></tr>");
  foreach (immutable i; 0 .. 5)
    writefln(`<tr><td style="font-weight: bold;">%d</td><td>%d</td><td>%d</td><td>%d</td></tr>`,
             i + 1, data[i][0], data[i][1], data[i][2]);
  writeln("</table>");
}
