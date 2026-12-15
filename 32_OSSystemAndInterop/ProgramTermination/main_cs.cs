// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is a ProcessExit handler; Environment.Exit(0) runs it, so the line after exit never prints.
using System;

bool problem = true;
AppDomain.CurrentDomain.ProcessExit += (sender, e) => Console.WriteLine("Cleanup: exit handler ran");
Console.WriteLine("The program is running");
if (problem)
{
    Console.WriteLine("A problem occurred: exiting early with status 0");
    Environment.Exit(0);
}
Console.WriteLine("This line won't be printed");
