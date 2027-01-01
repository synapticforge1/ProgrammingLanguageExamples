#!deno run
// Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D55): it computed Math.abs(a * b) directly; it now evaluates the string 'Math.abs(a * b)' with eval, with a and b in scope.
(function main() {
        let a: number = -5, b: number = 7;
        // Warning (security): eval runs any code in its text. Never give it text from outside, such as typed input, a file or a web page.
        let ans: number = eval('Math.abs(a * b)');
        console.log(ans);
}).call(this)
