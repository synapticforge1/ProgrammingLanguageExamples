// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function evalWithX(expr: string, a: number, b: number): number {
    let x = a;
    // Warning (security): eval runs any code in its text. Never give it text from outside, such as typed input, a file or a web page.
    const atA: number = eval(expr);
    x = b;
    const atB: number = eval(expr);
    return atB - atA;
}

console.log(evalWithX('2 ** x', 3, 5));
