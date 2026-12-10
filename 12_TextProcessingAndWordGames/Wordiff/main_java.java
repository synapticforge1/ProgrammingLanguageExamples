// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to a fixed script and the local word list. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public final class Main {

	// Interactive game, run with a fixed script so the output is the same every time: the players'
	// line and the moves come from SCRIPTED_INPUT instead of the keyboard, and the start word is fixed.
	private static final String START_WORD = "boat";
	private static final String[] SCRIPTED_INPUT = { "alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty" };
	private static int scriptPos = 0;

	// Stand-in for Scanner.nextLine(): print the prompt and the next scripted line.
	private static String readLine(String prompt) {
		String line = SCRIPTED_INPUT[scriptPos++];
		System.out.println(prompt + line);
		return line;
	}

	public static void main(String[] args) throws IOException {
		System.out.println("--- WELCOME TO WORDIFF ---");
		System.out.println("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.");
		System.out.println("Example: CAT -> COAT -> BOAT -> BOT");
		System.out.println("-".repeat(26));

		System.out.println("Initializing dictionary...");
		Set<String> dictionary = new HashSet<String>();
		for ( String line : Files.readAllLines(Path.of("rsc/words.txt")) ) {
			String word = line.trim().toLowerCase();
			if ( word.matches("[a-z]{3,}") ) {
				dictionary.add(word);
			}
		}
		if ( dictionary.isEmpty() ) {
			System.out.println("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
			return;
		}

		// The start word must be three or four letters long
		if ( ! dictionary.contains(START_WORD) || ( START_WORD.length() != 3 && START_WORD.length() != 4 ) ) {
			throw new IllegalStateException("bad start word");
		}
		List<String> wordsUsed = new ArrayList<String>();
		wordsUsed.add(START_WORD);

		List<String> playerNames = requestPlayerNames();
		System.out.println("\nStarting word: " + START_WORD);

		int turn = 0;
		while ( true ) {
			String name = playerNames.get(turn % playerNames.size());
			turn++;
			String currentWord = readLine(name + " (" + wordsUsed.get(wordsUsed.size() - 1) + "): ").trim().toLowerCase();
			if ( isWordiff(currentWord, wordsUsed, dictionary, true) ) {
				wordsUsed.add(currentWord);
			} else {
				System.out.println("\nGAME OVER " + name + "!");
				List<String> missed = couldHaveEntered(wordsUsed, dictionary);
				if ( ! missed.isEmpty() ) {
					System.out.println("You could have used: " + String.join(", ", missed));
				}
				break;
			}
		}
	}

	private static boolean isWordiff(String currentWord, List<String> wordsUsed, Set<String> dictionary, boolean comment) {
		if ( ! dictionary.contains(currentWord) ) {
			if ( comment ) System.out.println("That word is not in my dictionary");
			return false;
		}
		if ( wordsUsed.contains(currentWord) ) {
			if ( comment ) System.out.println("That word was already used.");
			return false;
		}

		String previousWord = wordsUsed.get(wordsUsed.size() - 1);
		if ( currentWord.length() < previousWord.length() ) {
			boolean ans = isLetterRemoved(previousWord, currentWord);
			if ( ! ans && comment ) System.out.println("Word is not derived by removal of one letter.");
			return ans;
		} else if ( currentWord.length() > previousWord.length() ) {
			int[] diff = new int[26];
			for ( char c : currentWord.toCharArray() ) diff[c - 'a']++;
			for ( char c : previousWord.toCharArray() ) diff[c - 'a']--;
			int extra = 0;
			for ( int d : diff ) if ( d > 0 ) extra += d;
			if ( extra != 1 ) {
				if ( comment ) System.out.println("More than one character insertion difference.");
				return false;
			}
			boolean ans = isLetterAdded(previousWord, currentWord);
			if ( ! ans && comment ) System.out.println("Word is not derived by insertion of one letter.");
			return ans;
		}
		boolean ans = isLetterChanged(previousWord, currentWord);
		if ( ! ans && comment ) System.out.println("More or less than exactly one character changed.");
		return ans;
	}

	private static boolean isLetterRemoved(String previousWord, String currentWord) {
		for ( int i = 0; i < previousWord.length(); i++ ) {
		    if ( currentWord.equals(previousWord.substring(0, i) + previousWord.substring(i + 1)) ) {
		    	return true;
		    }
		}
		return false;
	}

	private static boolean isLetterAdded(String previousWord, String currentWord) {
		return isLetterRemoved(currentWord, previousWord);
	}

	private static boolean isLetterChanged(String previousWord, String currentWord) {
		if ( previousWord.length() != currentWord.length() ) {
			return false;
		}

		int differenceCount = 0;
		for ( int i = 0; i < currentWord.length(); i++ ) {
		    differenceCount += ( currentWord.charAt(i) == previousWord.charAt(i) ) ? 0 : 1;
		}
		return differenceCount == 1;
	}

	// Valid alternative words in alphabetical order, at most ten of them.
	private static List<String> couldHaveEntered(List<String> wordsUsed, Set<String> dictionary) {
		List<String> result = new ArrayList<String>();
	    for ( String word : dictionary ) {
		    if ( ! wordsUsed.contains(word) && isWordiff(word, wordsUsed, dictionary, false) ) {
		        result.add(word);
		    }
	    }
	    Collections.sort(result);
	    return result.size() > 10 ? new ArrayList<String>(result.subList(0, 10)) : result;
	}

	private static List<String> requestPlayerNames() {
		String line = readLine("Space separated list of contestants (leave empty for single player): ").trim();
		List<String> playerNames = new ArrayList<String>();
		if ( line.isEmpty() ) {
			playerNames.add("User");
			return playerNames;
		}
		for ( String n : line.split("\\s+") ) {
			playerNames.add(n.substring(0, 1).toUpperCase() + n.substring(1).toLowerCase());
		}
	    return playerNames;
	}

}
