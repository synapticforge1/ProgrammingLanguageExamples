// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Cleanup is an atexit handler; exit(0) runs it, so the line after exit never prints.
import Foundation

let problem = true
atexit { print("Cleanup: exit handler ran") }
print("The program is running")
if problem {
    print("A problem occurred: exiting early with status 0")
    exit(0)
}
print("This line won't be printed")
