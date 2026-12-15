// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Rust has no exit hooks and std::process::exit skips destructors, so the cleanup function is called just before the exit.
use std::process;

fn cleanup() {
    println!("Cleanup: exit handler ran");
}

fn main() {
    let problem = true;
    println!("The program is running");
    if problem {
        println!("A problem occurred: exiting early with status 0");
        cleanup();
        process::exit(0);
    }
    println!("This line won't be printed");
}
