// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D47): dropped the typeof line and the === / !== identity lines; a blank line now starts each group.
function format(value: any): string {
    return typeof value === 'string' ? `'${value}'` : `${value}`;
}

function compare(a: any, b: any) {
    console.log();
    if (a < b) console.log(`${format(a)} is strictly less than ${format(b)}`);
    if (a <= b) console.log(`${format(a)} is less than or equal to ${format(b)}`);
    if (a > b) console.log(`${format(a)} is strictly greater than ${format(b)}`);
    if (a >= b) console.log(`${format(a)} is greater than or equal to ${format(b)}`);
    if (a == b) console.log(`${format(a)} is equal to ${format(b)}`);
    if (a != b) console.log(`${format(a)} is not equal to ${format(b)}`);
}

compare('YUP', 'YUP');
compare('BALL', 'BELL');
compare('24', '123');
compare(24, 123);
compare(5.0, 5);
