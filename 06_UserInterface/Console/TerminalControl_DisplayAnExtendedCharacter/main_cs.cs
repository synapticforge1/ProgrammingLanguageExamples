// Rosetta Code: Terminal control/Display an extended character - https://rosettacode.org/wiki/Terminal_control/Display_an_extended_character
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to print the pound sign as UTF-8 bytes. See ATTRIBUTION.md.
class Program
{
    static void Main()
    {
        System.Console.OutputEncoding = new System.Text.UTF8Encoding(false);
        System.Console.WriteLine("£");
    }
}
