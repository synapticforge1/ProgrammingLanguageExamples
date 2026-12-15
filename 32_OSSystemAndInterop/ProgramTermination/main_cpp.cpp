// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is an atexit handler; std::exit(0) runs it, so the line after exit never prints.
#include <cstdio>
#include <cstdlib>

static void cleanup() {
    std::puts("Cleanup: exit handler ran");
}

int main() {
    bool problem = true;
    std::atexit(cleanup);
    std::puts("The program is running");
    if (problem) {
        std::puts("A problem occurred: exiting early with status 0");
        std::exit(0);
    }
    std::puts("This line won't be printed");
    return 0;
}
