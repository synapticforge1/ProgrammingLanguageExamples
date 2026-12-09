function format(value: any): string {
    return typeof value === 'string' ? `'${value}'` : `${value}`;
}

function compare(a: any, b: any) {
    console.log(`\n${format(a)} is of type ${typeof a} and ${format(b)} is of type ${typeof b}`);
    if (a < b) console.log(`${format(a)} is strictly less than ${format(b)}`);
    if (a <= b) console.log(`${format(a)} is less than or equal to ${format(b)}`);
    if (a > b) console.log(`${format(a)} is strictly greater than ${format(b)}`);
    if (a >= b) console.log(`${format(a)} is greater than or equal to ${format(b)}`);
    if (a == b) console.log(`${format(a)} is equal to ${format(b)}`);
    if (a != b) console.log(`${format(a)} is not equal to ${format(b)}`);
    if (a === b) console.log(`${format(a)} has object identity with ${format(b)}`);
    if (a !== b) console.log(`${format(a)} has negated object identity with ${format(b)}`);
}

compare('YUP', 'YUP');
compare('BALL', 'BELL');
compare('24', '123');
compare(24, 123);
compare(5.0, 5);