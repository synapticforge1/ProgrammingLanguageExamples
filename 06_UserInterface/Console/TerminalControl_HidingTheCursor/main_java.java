// Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
// Transliterated from main_go.go (Rosetta Code has no Java solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
public class Main {
    public static void main(String[] args) {
        System.out.print("\u001b[?25l\n"); // hide
        System.out.print("\u001b[?25h\n"); // show
        System.out.flush();
    }
}
