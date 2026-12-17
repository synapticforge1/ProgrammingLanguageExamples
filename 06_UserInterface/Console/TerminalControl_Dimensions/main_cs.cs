// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for the shared output (window size only; D65: when stdout is not a console it prints the fallback 80 x 25). See ATTRIBUTION.md.
int windowHeight = 25;
int windowWidth = 80;
if (!Console.IsOutputRedirected)
{
    windowHeight = Console.WindowHeight;
    windowWidth = Console.WindowWidth;
}

Console.WriteLine("(" + windowWidth + ", " + windowHeight + ")");
