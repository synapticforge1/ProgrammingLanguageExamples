// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Adapted from the Rosetta Code Java solution (GFDL 1.3) (D65: no sleep, countdown lines match the shared output). See ATTRIBUTION.md.
public class Main
{
    public static void main(String[] args) {
        System.out.print("\033[?1049h\033[H\n");
        System.out.print("Alternate buffer!\n");
        for (int i = 5; i > 0; i--) {
            System.out.printf("Going back in: %d\n", i);
        }
        System.out.print("\033[?1049l\n");
    }
}
