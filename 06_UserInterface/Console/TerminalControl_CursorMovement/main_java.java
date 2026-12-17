// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_kt.kt (Rosetta Code has no Java solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
public class Main {
    static final String ESC = "\u001B";
    static final int MAXX = 80; // fallback screen size (D65)
    static final int MAXY = 24;

    static void put(String code) {
        System.out.print(ESC + code);
    }

    public static void main(String[] args) {
        put("[2J");     // clear the screen first
        put("[10;10H"); // an initial position
        put("[1D");     // left
        put("[1C");     // right
        put("[1A");     // up
        put("[1B");     // down
        put("[1G");     // beginning of line
        put("[" + MAXX + "G");              // end of line
        put("[H");                          // top left
        put("[" + MAXY + ";" + MAXX + "H"); // bottom right
        System.out.print("\n");
        System.out.flush();
    }
}
