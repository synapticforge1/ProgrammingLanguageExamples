// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Based on the Rosetta Code Java solution (GFDL 1.3), with a class and main added; fixed strings replace the input file and trim() the task's trimming rule. See ATTRIBUTION.md.
public class Main {
    static String removeComments(String line, String sep) {
        return line.split("[" + sep + "]")[0].trim();
    }

    public static void main(String[] args) {
        String input = "apples ; pears # and bananas";
        System.out.println(removeComments(input, ";#"));
        System.out.println(removeComments(input, "!"));
    }
}
