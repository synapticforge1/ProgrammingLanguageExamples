// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function show(s: string): void {
    console.log("'" + s.replace(/\t/g, "\\t").replace(/\r/g, "\\r").replace(/\n/g, "\\n") + "'");
}

const s: string = " \t \r \n String with spaces  \t  \r  \n  ";
show(s);
show(s.trimStart());
show(s.trimEnd());
show(s.trim());
