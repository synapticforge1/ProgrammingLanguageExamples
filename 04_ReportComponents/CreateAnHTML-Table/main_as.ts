// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The random numbers are replaced by one fixed table so the output is deterministic.
const FIXED: i32[] = [4821, 7305, 1962, 9140, 2577, 6038, 3316, 8891, 5724,
    7059, 1483, 9276, 2648, 6512, 3897];
let next: i32 = 0;
function rand9999(): i32 {
    return FIXED[next++];
}

function tag(name: string, txt: string, attr: string = ""): string {
    return "<" + name + attr + ">" + txt + "</" + name + ">";
}

const cols = ",X,Y,Z".split(",");
let ths = "";
for (let i = 0; i < cols.length; i++) ths += tag("th", cols[i]);
const header = tag("tr", ths) + "\n";

let rows = "";
for (let i = 0; i < 5; i++) {
    let cells = tag("td", (i + 1).toString(), ' style="font-weight: bold;"');
    for (let j = 0; j < 3; j++) cells += tag("td", rand9999().toString());
    if (i > 0) rows += "\n";
    rows += tag("tr", cells);
}
console.log(tag("table", "\n" + header + rows + "\n"));
