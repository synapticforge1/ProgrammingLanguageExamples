// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
public class Main {
    static void show(int first, int last) {
        for (int n = first; n <= last; n++) {
            System.out.println(n / 9.0);
        }
    }

    public static void main(String[] args) {
        show(1, 18);
        show(56998, 57006);
    }
}
