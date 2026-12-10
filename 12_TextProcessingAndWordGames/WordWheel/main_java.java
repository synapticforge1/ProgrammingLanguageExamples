// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.function.Predicate;

public final class Main {

	public static void main(String[] args) throws IOException {
		String wordWheel = "N  D  E"
				         + "O  K  G"
				         + "E  L  W";

		List<String> words = Files.readAllLines(Path.of("rsc/unixdict.txt"));

		String allLetters = wordWheel.toLowerCase().replace(" ", "");
		String middleLetter = allLetters.substring(4, 5);

		Predicate<String> firstFilter = word -> word.contains(middleLetter) && 2 < word.length() && word.length() < 10;
		// Each letter may be used only as many times as it appears in the wheel.
		Predicate<String> secondFilter = word -> {
			StringBuilder letters = new StringBuilder(allLetters);
			for ( char ch : word.toCharArray() ) {
				int index = letters.indexOf(String.valueOf(ch));
				if ( index == -1 ) {
					return false;
				}
				letters.deleteCharAt(index);
			}
			return true;
		};
		Predicate<String> correctWords = firstFilter.and(secondFilter);

		List<String> found = words.stream().filter(correctWords).toList();
		System.out.println("Found " + found.size() + " words:");
		found.forEach(System.out::println);
	}

}
