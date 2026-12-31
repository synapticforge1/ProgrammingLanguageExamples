// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (rsc/subleqCode.txt). See ATTRIBUTION.md.
import std.algorithm : map;
import std.array : array, split;
import std.conv : to;
import std.file : readText;
import std.stdio;

void main() {
    // rsc/subleqCode.txt: the number of words, then the words
    int[] mem = readText("rsc/subleqCode.txt").split()[1 .. $].map!(to!int).array;

    int instructionPointer = 0;

    do {
        int a = mem[instructionPointer];
        int b = mem[instructionPointer + 1];

        if (a == -1) {
            int input;
            readf!" %d"(input);
            mem[b] = input;
        } else if (b == -1) {
            write(cast(char) mem[a]);
        } else {
            mem[b] -= mem[a];
            if (mem[b] < 1) {
                instructionPointer = mem[instructionPointer + 2];
                continue;
            }
        }

        instructionPointer += 3;
    } while (instructionPointer >= 0);
}
