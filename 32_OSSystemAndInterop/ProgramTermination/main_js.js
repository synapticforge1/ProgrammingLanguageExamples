// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is a process "exit" listener; process.exit(0) runs it, so the line after exit never prints.
const problem = true;
process.on("exit", () => console.log("Cleanup: exit handler ran"));
console.log("The program is running");
if (problem) {
    console.log("A problem occurred: exiting early with status 0");
    process.exit(0);
}
console.log("This line won't be printed");
