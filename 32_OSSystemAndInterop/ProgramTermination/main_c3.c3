// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Cleanup is a libc atexit handler; libc::exit(0) runs it, so the line after exit never prints.
import std::io;
import libc;

fn void cleanup() {
    io::printn("Cleanup: exit handler ran");
    (void)io::stdout().flush();
}

fn void main() {
    bool problem = true;
    libc::atexit(&cleanup);
    io::printn("The program is running");
    if (problem) {
        io::printn("A problem occurred: exiting early with status 0");
        libc::exit(0);
    }
    io::printn("This line won't be printed");
}
