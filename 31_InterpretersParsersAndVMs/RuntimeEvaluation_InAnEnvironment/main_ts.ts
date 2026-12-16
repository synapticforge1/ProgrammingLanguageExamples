// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_js.js (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function evalWithX(expr: string, a: number, b: number): number {
    let x = a;
    const atA: number = eval(expr);
    x = b;
    const atB: number = eval(expr);
    return atB - atA;
}

console.log(evalWithX('2 ** x', 3, 5));
