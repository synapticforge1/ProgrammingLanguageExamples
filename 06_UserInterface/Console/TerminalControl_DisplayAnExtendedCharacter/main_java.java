// Rosetta Code: Terminal control/Display an extended character - https://rosettacode.org/wiki/Terminal_control/Display_an_extended_character
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to print the pound sign as UTF-8 bytes. See ATTRIBUTION.md. The second RC line is dropped.
import java.io.PrintStream;
import java.io.UnsupportedEncodingException;

public class Main
{
    public static void main(String[] args) throws UnsupportedEncodingException
    {
        PrintStream writer = new PrintStream(System.out, true, "UTF-8");
        writer.print("£\n");
    }
}
