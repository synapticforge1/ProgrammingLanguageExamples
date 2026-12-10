// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

public class Main {
    public static void main(String[] args) {
        String[][] pairs = {
            {"ALLOW", "LOLLY"}, {"CHANT", "LATTE"}, {"ROBIN", "ALERT"},
            {"ROBIN", "SONIC"}, {"ROBIN", "ROBIN"}, {"BULLY", "LOLLY"},
            {"ADAPT", "SÅLÅD"}, {"Ukraine", "Ukraíne"}, {"BBAAB", "BBBBBAA"},
            {"BBAABBB", "AABBBAA"}
        };
        java.io.PrintStream out = new java.io.PrintStream(System.out, true, java.nio.charset.StandardCharsets.UTF_8);
        out.println("Target -> Guess -> Scores\n");
        for (String[] pair : pairs) {
            out.println(wordleReport(pair[0], pair[1]));
        }
    }

    private static String wordleReport(String target, String guess) {
        String[] names = {"gray", "amber", "green"};
        if (target.length() != 5) return target + ": Expected 5 character target.";
        if (guess.length() != 5) return guess + ": Expected 5 character guess.";
        List<Integer> scores = wordle(target, guess);
        return target + " -> " + guess + " -> " + scores + " -> "
            + scores.stream().map(s -> names[s]).collect(Collectors.joining(" "));
    }

    // 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
    private static List<Integer> wordle(String answer, String guess) {
        final int guessLength = guess.length();
        if (answer.length() != guessLength) {
            throw new AssertionError("The two words must be of the same length.");
        }
        char[] answerCopy = answer.toCharArray();
        List<Integer> result = new ArrayList<>(Arrays.asList(new Integer[guessLength]));
        for (int i = 0; i < guessLength; i++) {
            result.set(i, 0);
            if (answer.charAt(i) == guess.charAt(i)) {
                answerCopy[i] = NULL;
                result.set(i, 2);
            }
        }
        for (int i = 0; i < guessLength; i++) {
            if (result.get(i) == 2) continue;
            int index = new String(answerCopy).indexOf(guess.charAt(i));
            if (index >= 0) {
                answerCopy[index] = NULL;
                result.set(i, 1);
            }
        }
        return result;
    }

    private static final char NULL = '\0';
}
