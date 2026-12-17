// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the std/flags parse() import (a network fetch, and it consumed -c and -h as flags so no argument printed) is gone; Deno.args is used directly.

function main(args: string[]): void {
    for (let i = 0; i < args.length; i++) {
        console.log(`argument #${i} is ${args[i]}`);
    }
}

main(Deno.args);
