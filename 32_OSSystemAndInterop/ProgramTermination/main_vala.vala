// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Cleanup is a C atexit handler (bound here, since verify passes no --pkg posix); Process.exit (0) runs it, so the line after exit never prints.
[CCode (has_target = false)]
delegate void ExitHandler ();

[CCode (cname = "atexit", cheader_filename = "stdlib.h")]
extern int c_atexit (ExitHandler handler);

void cleanup () {
    print ("Cleanup: exit handler ran\n");
}

void main () {
    bool problem = true;
    c_atexit (cleanup);
    print ("The program is running\n");
    if (problem) {
        print ("A problem occurred: exiting early with status 0\n");
        Process.exit (0);
    }
    print ("This line won't be printed\n");
}
