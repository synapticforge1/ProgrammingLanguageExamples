// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changes: class Main, reads rsc/tasklist_sorenson.txt, ties sort by task text descending, output format.
import java.io.IOException;
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public final class Main {

	public static void main(String[] args) throws IOException {
		PrintStream out = new PrintStream(System.out, false, StandardCharsets.UTF_8);
		List<String> tasks = Files.readAllLines(Path.of("rsc/tasklist_sorenson.txt"), StandardCharsets.UTF_8);

		List<String> tests = List.of(
			"Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers" );

		record TaskValue(String task, double value) {}

		for ( String test : tests ) {
			List<TaskValue> taskValues = new ArrayList<TaskValue>();
			Map<String, Integer> bigramsTest = createBigrams(test);
			for ( String task : tasks ) {
				double value = sorensenDice(bigramsTest, createBigrams(task));
				taskValues.add( new TaskValue(task, value) );
			}

			Collections.sort(taskValues, (one, two) -> {
				int c = Double.compare(two.value, one.value);
				return c != 0 ? c : two.task.compareTo(one.task);
			});

			out.print("\n" + test + ":\n");
			for ( int i = 0; i < 5; i++ ) {
				out.print(String.format("  %.6f  %s\n", taskValues.get(i).value, taskValues.get(i).task));
			}
		}
		out.flush();
	}

	private static double sorensenDice(Map<String, Integer> bigramsOne, Map<String, Integer> bigramsTwo) {
		int intersectionSize = 0;
		for ( Map.Entry<String, Integer> entry : bigramsOne.entrySet() ) {
			if ( bigramsTwo.keySet().contains(entry.getKey()) ) {
				intersectionSize += Math.min(entry.getValue(), bigramsTwo.get(entry.getKey()));
			}
		}
	    return 2.0 * intersectionSize / ( size(bigramsOne) + size(bigramsTwo) );
	}

	private static Map<String, Integer> createBigrams(String text) {
		Map<String, Integer> result = new HashMap<String, Integer>();
		for ( String word : text.toLowerCase().split(" ") ) {
			if ( word.length() == 1 ) {
				result.merge(word, 1, Integer::sum);
			} else {
				for ( int i = 0; i < word.length() - 1; i++ ) {
					result.merge(word.substring(i, i + 2), 1, Integer::sum);
				}
			}
		}
		return result;
	}

	private static int size(Map<String, Integer> map) {
		return map.values().stream().mapToInt(Integer::intValue).sum();
	}

}
