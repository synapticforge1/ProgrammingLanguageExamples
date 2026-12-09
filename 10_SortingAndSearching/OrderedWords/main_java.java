// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class Main {

    public static void main(String[] aArgs) throws IOException {
        List<String> ordered = Files.lines(Path.of("rsc/unixdict.txt"))
                                    .filter( word -> isOrdered(word) ).toList();
                
        final int maxLength = ordered.stream().map( word -> word.length() ).max(Integer::compare).get();
        ordered.stream().filter( word -> word.length() == maxLength ).forEach(System.out::println);    
    }
    
    private static boolean isOrdered(String aWord) {
        return aWord.chars()
                    .mapToObj( i -> (char) i )
                    .sorted()
                    .map(String::valueOf)
                    .reduce("", String::concat)
                    .equals(aWord);
    }

}
