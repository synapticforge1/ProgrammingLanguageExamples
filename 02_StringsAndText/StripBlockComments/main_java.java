// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code's Java solution strips only non-nested comments, which the shared data does not allow). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.util.List;

public class Main {
    // Strips first nest of block comments
    static String commentStripper1(String txt, String deliml, String delimr) {
        String out = "";
        if (txt.contains(deliml)) {
            int indx = txt.indexOf(deliml);
            out += txt.substring(0, indx);
            txt = txt.substring(indx + deliml.length());
            txt = commentStripper1(txt, deliml, delimr);
            if (!txt.contains(delimr)) {
                throw new AssertionError("Cannot find closing comment delimiter in " + txt);
            }
            indx = txt.indexOf(delimr);
            out += txt.substring(indx + delimr.length());
        } else {
            out = txt;
        }
        return out;
    }

    // Strips nests of block comments
    static String stripComments(String beginToken, String endToken, String input) {
        while (input.contains(beginToken)) {
            input = commentStripper1(input, beginToken, endToken);
        }
        return input;
    }

    public static void main(String[] args) {
        System.out.println("\nNON-NESTED BLOCK COMMENT EXAMPLE:");
        String sample = String.join("\n", List.of(
            "  /**",
            "   * Some comments",
            "   * longer comments here that we can parse.",
            "   *",
            "   * Rahoo ",
            "   */",
            "   function subroutine() {",
            "    a = /* inline comment */ b + c ;",
            "   }",
            "   /*/ <-- tricky comments */",
            "",
            "   /**",
            "    * Another comment.",
            "    */",
            "    function something() {",
            "    }"));
        System.out.println(stripComments("/*", "*/", sample));

        System.out.println("\nNESTED BLOCK COMMENT EXAMPLE:");
        sample = String.join("\n", List.of(
            "  /**",
            "   * Some comments",
            "   * longer comments here that we can parse.",
            "   *",
            "   * Rahoo ",
            "   *//*",
            "   function subroutine() {",
            "    a = /* inline comment */ b + c ;",
            "   }",
            "   /*/ <-- tricky comments */",
            "   */",
            "   /**",
            "    * Another comment.",
            "    */",
            "    function something() {",
            "    }"));
        System.out.println(stripComments("/*", "*/", sample));
    }
}
