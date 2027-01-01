// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
public class Main {
    static String runner() {
        // A pre-sized StringBuilder avoids repeated concatenation.
        StringBuilder sb = new StringBuilder(8_000_000);
        for (int i = 1; i <= 1_000_000; i++) {
            sb.append(i).append(' ');
        }
        return sb.toString();
    }

    public static void main(String[] args) {
        long start = System.nanoTime();
        String output = runner();
        long end = System.nanoTime();

        // The string itself is not printed (about 6.9 MB); a summary read back from it is.
        long count = output.chars().filter(c -> c == ' ').count();
        int last = output.lastIndexOf(' ', output.length() - 2) + 1;
        System.out.println("Built a string of " + count + " numbers: " + output.length() + " characters");
        System.out.println("Last number: " + output.substring(last, output.length() - 1));

        System.err.println((end - start) / 1e6 + " milli-s");
    }
}
