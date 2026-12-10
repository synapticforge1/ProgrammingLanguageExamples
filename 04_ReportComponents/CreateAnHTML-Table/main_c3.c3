// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// The random numbers are replaced by one fixed table.
const int[3][5] DATA = {
    {4821, 7305, 1962}, {9140, 2577, 6038}, {3316, 8891, 5724},
    {7059, 1483, 9276}, {2648, 6512, 3897}
};

fn void main()
{
    io::printn("<table>");
    io::printn("<tr><th></th><th>X</th><th>Y</th><th>Z</th></tr>");
    for (int i = 0; i < 5; i++)
    {
        io::printfn("<tr><td style=\"font-weight: bold;\">%d</td><td>%d</td><td>%d</td><td>%d</td></tr>",
            i + 1, DATA[i][0], DATA[i][1], DATA[i][2]);
    }
    io::printn("</table>");
}
