// Rosetta Code: Write language name in 3D ASCII - https://rosettacode.org/wiki/Write_language_name_in_3D_ASCII
// Adapted from the Rosetta Code Java solution (GFDL 1.3), printing the shared Rosetta art instead of its own language name (D66: the shared art). See ATTRIBUTION.md.
// Changed (D66): the Rosetta Code program draws its text with its own font tables, which cannot make the shared larry3d art, so the art lines are printed from a table.
public class Main {
    static final String[] ROWS = {
        " ____                                      __         __",
        "/\\  _`\\                                   /\\ \\__     /\\ \\__",
        "\\ \\ \\L\\ \\      ___      ____     __       \\ \\ ,_\\    \\ \\ ,_\\      __",
        " \\ \\ ,  /     / __`\\   /',__\\   /'__`\\     \\ \\ \\/     \\ \\ \\/    /'__`\\",
        "  \\ \\ \\\\ \\   /\\ \\L\\ \\ /\\__, `\\ /\\  __/      \\ \\ \\_     \\ \\ \\_  /\\ \\L\\.\\_",
        "   \\ \\_\\ \\_\\ \\ \\____/ \\/\\____/ \\ \\____\\      \\ \\__\\     \\ \\__\\ \\ \\__/.\\_\\",
        "    \\/_/\\/ /  \\/___/   \\/___/   \\/____/       \\/__/      \\/__/  \\/__/\\/_/"
    };

    public static void main(String[] args) {
        System.out.println(String.join("\n", ROWS));
    }
}
