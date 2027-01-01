// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the std/flags parse() import (a network fetch, and it consumed -c and -h as flags so no argument printed) is gone; process.argv.slice(2) is used directly.
// Changed (D92): Node's standard library replaces Deno's.
import process from "node:process";

function main(args: string[]): void {
    for (let i = 0; i < args.length; i++) {
        console.log(`argument #${i} is ${args[i]}`);
    }
}

main(process.argv.slice(2));
