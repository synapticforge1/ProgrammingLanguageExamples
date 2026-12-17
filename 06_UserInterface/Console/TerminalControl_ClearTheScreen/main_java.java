// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Adapted from the Rosetta Code Java solution (GFDL 1.3) (D65: ESC [ 2 J plus cursor-home). See ATTRIBUTION.md.
public class Main
{
    public static void main (String[] args)
    {
        System.out.print("\033[2J\033[H");
        System.out.flush();
    }
}
