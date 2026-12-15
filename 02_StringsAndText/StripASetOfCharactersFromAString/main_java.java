// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.function.BiFunction;
import java.util.stream.Collectors;

public final class Main {

	public static void main(String[] args) {
		BiFunction<String, String, String> stripCharacters = (string, characters) -> string.chars()
			.mapToObj(Character::toString).filter( s -> ! characters.contains(s) ).collect(Collectors.joining(""));
		
		System.out.println(stripCharacters.apply("She was a soul stripper. She took my heart!", "aei"));
	}

}
