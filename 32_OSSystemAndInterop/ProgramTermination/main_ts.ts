// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Cleanup is an "exit" listener; process.exit(0) runs it, so the line after exit never prints.
import process from "node:process";

const problem = true;
process.on("exit", () => console.log("Cleanup: exit handler ran"));
console.log("The program is running");
if (problem) {
    console.log("A problem occurred: exiting early with status 0");
    process.exit(0);
}
console.log("This line won't be printed");
