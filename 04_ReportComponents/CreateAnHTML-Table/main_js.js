// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The random numbers (Math.floor(Math.random() * 10000)) are replaced by one fixed table.
const DATA = [
    [4821, 7305, 1962], [9140, 2577, 6038], [3316, 8891, 5724],
    [7059, 1483, 9276], [2648, 6512, 3897],
];

// Builds the table as text; the original page builds DOM nodes with ce()/a().
function ce(tag, txt, attr) {
    return '<' + tag + (attr || '') + '>' + (txt === undefined ? '' : txt) + '</' + tag + '>';
}

function make_table(cols, rows) {
    let tr = ce('th');
    const z = 'Z'.charCodeAt(0);
    for (let l = z - cols + 1; l <= z; l++)
        tr += ce('th', String.fromCharCode(l));
    let out = '<table>\n' + ce('tr', tr) + '\n';
    for (let r = 1; r <= rows; r++) {
        let row = ce('td', r, ' style="font-weight: bold;"');
        for (let c = 0; c < cols; c++)
            row += ce('td', DATA[r - 1][c]);
        out += ce('tr', row) + '\n';
    }
    return out + '</table>';
}

console.log(make_table(3, 5));
