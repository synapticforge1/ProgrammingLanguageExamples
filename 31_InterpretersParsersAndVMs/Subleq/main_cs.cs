// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (rsc/subleqCode.txt). See ATTRIBUTION.md.
using System;
using System.IO;
using System.Linq;

namespace Subleq {
    class Program {
        static void Main(string[] args) {
            // rsc/subleqCode.txt: the number of words, then the words
            int[] mem = File.ReadAllText("rsc/subleqCode.txt")
                .Split((char[])null, StringSplitOptions.RemoveEmptyEntries)
                .Skip(1).Select(int.Parse).ToArray();

            int instructionPointer = 0;

            do {
                int a = mem[instructionPointer];
                int b = mem[instructionPointer + 1];

                if (a == -1) {
                    mem[b] = Console.Read();
                }
                else if (b == -1) {
                    Console.Write((char)mem[a]);
                }
                else {
                    mem[b] -= mem[a];
                    if (mem[b] < 1) {
                        instructionPointer = mem[instructionPointer + 2];
                        continue;
                    }
                }

                instructionPointer += 3;
            } while (instructionPointer >= 0);
        }
    }
}
